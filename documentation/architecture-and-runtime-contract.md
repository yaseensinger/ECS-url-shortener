# Architecture and Runtime Contract

This document records the intended deployment shape and the application behavior that the infrastructure must support. It separates behavior visible in the current code from decisions for the production deployment so that planned behavior is not mistaken for implemented behavior.

## Current application shape

| Service | Language | Current responsibility | Current runtime inputs |
|---|---|---|---|
| API | Python / FastAPI | Create short links, redirect visitors, expose a URL's click count, publish click events | `DATABASE_URL` for PostgreSQL or `TABLE_NAME` for DynamoDB; optional `SQS_QUEUE_URL`; optional `BASE_URL` |
| Worker | Go | Intended to consume click events and persist raw and hourly analytics | `DATABASE_URL`, `SQS_QUEUE_URL`; optional `HEALTH_PORT` (default `8090`) |
| Dashboard | Go | Read summary, per-link, recent-click, and top-link analytics | `DATABASE_URL`; optional `PORT` (default `8081`) |

The local Compose setup runs PostgreSQL, LocalStack SQS, and all three services. Its database URL disables TLS for local use; production must use encrypted database connections. The API has both PostgreSQL and DynamoDB adapters, but the worker and dashboard require PostgreSQL. Since the selected AWS design uses RDS PostgreSQL, PostgreSQL is the production backend. DynamoDB remains a supported code path for development or a future alternative, not part of the current AWS deployment design.

## HTTP contract

### API

| Method and path | Current behavior |
|---|---|
| `GET /healthz` | Returns status, current Unix timestamp, and selected database backend. It initializes the backend, but does not perform a database query. |
| `POST /shorten` | Accepts JSON with a `url` property, saves a mapping, and returns the code and short URL. `BASE_URL` controls the returned short URL prefix. |
| `GET /stats/{short_id}` | Returns the stored destination and click count, or 404. |
| `GET /{short_id}` | Looks up the destination, increments the database click counter, attempts to publish a click event, then redirects. |

Creation currently derives an eight-character code from a SHA-256 hash of the supplied URL. URL validation, collision handling, request size limits, rate limiting, and authentication are not currently implemented. Treat these as production-readiness work, not guarantees of this contract.

Click event JSON currently contains `short_code`, `ip`, `user_agent`, `referer`, and an RFC 3339 UTC `timestamp`. The API logs and continues if SQS publishing fails, so a redirect may succeed without an analytics event. The current code increments the `urls.clicks` counter directly and also emits an event.

### Worker

The worker's intended data model includes `click_events` and `click_stats_hourly`. It exposes `GET /healthz` on port 8090 by default. **SQS receiving and deletion are not implemented**: the receive function currently returns no messages. The event processing function inserts raw events and increments hourly counts, but there is no idempotency key or transaction spanning those writes. These are known implementation gaps.

### Dashboard

The dashboard exposes `GET /healthz`, `/summary`, `/url/{code}`, `/recent`, and `/top` on port 8081 by default. It reads URL and analytics tables in PostgreSQL. The routes currently have no authentication or authorization. Do not expose this service publicly until access control and privacy requirements are implemented.

## Production architecture decision

**Status: target decision for implementation; not yet fully wired in Terraform.**

### Chosen request and data flow

1. Internet traffic enters an HTTPS Application Load Balancer in public subnets.
2. The ALB routes public URL creation, redirect, and stats requests to the Python API running as an ECS Fargate service in private subnets.
3. The API reads and writes URL mappings in private RDS PostgreSQL.
4. On a redirect, the API publishes a click event to SQS. The Go worker runs privately on ECS, consumes messages, and writes analytics to PostgreSQL.
5. The Go dashboard reads PostgreSQL analytics, but remains private or is protected by authentication before public access is enabled.
6. ECR stores versioned images. CloudWatch receives service logs and metrics and supports alarms and operational investigation.

The VPC should span at least two Availability Zones. RDS should be private, encrypted, backed up, and protected from accidental deletion in production. Private ECS tasks should reach ECR, SQS, Secrets Manager, and CloudWatch through VPC endpoints or through an explicitly chosen NAT design. The chosen egress design should account for endpoint hourly/data charges, image pulls, patching, and any external services the containers need.

### Decisions and reasons

| Decision | Reason and trade-off |
|---|---|
| PostgreSQL on RDS is the production source of truth. | It is already the common persistence model required by the Go worker and dashboard, and it supports URL records plus relational analytics. It requires connection management, schema migrations, backup/restore planning, and database capacity management. |
| Use RDS-managed master credentials (`manage_master_user_password = true`). | AWS generates and stores the master credential, avoiding a plaintext password in `.tfvars`. Runtime services should use a separate least-privilege application DB user; they should not use the master account. Supply host/name as non-secret runtime configuration and credentials through Secrets Manager. |
| Use SQS to decouple redirects from analytics writes. | Queueing keeps analytics database work out of the redirect's critical path and absorbs short worker/database interruptions. Delivery is at least once, so worker writes must be idempotent. A DLQ and alarms are needed to surface poison messages. |
| Keep the redirect path responsive when event publication fails, initially. | The current API logs SQS errors and still redirects. This favors link availability but can lose analytics. If analytics completeness becomes a business requirement, introduce a transactional outbox or another durable publishing strategy. |
| Make the worker the sole writer of analytics click counts. | Maintaining counts both synchronously in the API and asynchronously in the worker creates inconsistent totals when either step fails. The target design should define analytics counts as processed events and remove the API-side increment. This means counts can lag behind redirects. |
| Defer Redis until measurements justify it. | It is not currently used by the application. Adding it now increases cost and operational surface without a demonstrated bottleneck. Reconsider when database load or redirect latency measurements show a caching need. |
| Keep the dashboard private until authenticated. | Current dashboard endpoints expose aggregate and visitor-level data without access control. Private routing or authentication reduces exposure; public access can be considered after an access-control design is implemented. |
| Use separate dev and prod environments, with immutable image references. | This supports safe validation and repeatable promotion. A mutable `latest` tag makes it harder to identify exactly what is deployed or roll back to a known image. |

## Runtime configuration contract for AWS

The following is the target interface. Terraform and application code still need to be aligned to it.

| Variable | API | Worker | Dashboard | Secret? | Purpose |
|---|---:|---:|---:|---:|---|
| `DATABASE_URL` | yes | yes | yes | yes | Full PostgreSQL URL from Secrets Manager, including endpoint, database, credentials, and `sslmode=require` |
| `SQS_QUEUE_URL` | yes | yes | no | no | Main analytics queue URL |
| `BASE_URL` | yes | no | no | no | Public origin used to form returned short links |
| `PORT` | no | optional | optional | no | HTTP listen port where applicable |
| `HEALTH_PORT` | no | optional | no | no | Worker health endpoint port (default 8090) |

The AWS runtime contract uses a complete connection URL because the supplied Python and Go programs already accept `DATABASE_URL`, and application code is being treated as fixed. Terraform creates a Secrets Manager secret and ECS injects its value under the `DATABASE_URL` name. Terraform manages the secret metadata, while the connection string value is entered directly into Secrets Manager so the password is not recorded in Terraform configuration or state. The URL must be kept synchronized if the database credentials change.

### Populating the database URL secret

The RDS-managed master secret and the application connection URL secret are separate. The former stores RDS's generated credentials as JSON; the latter stores the full URL required by the current containers. Before creating the ECS services:

1. Provision the network, security groups, RDS instance, and `aws_secretsmanager_secret.database_url` resource.
2. Retrieve the database endpoint and database name from Terraform outputs. Retrieve the RDS-managed master credentials from Secrets Manager.
3. Form `postgresql://<username>:<URL-encoded-password>@<endpoint>:5432/<database-name>?sslmode=require` and enter it as the secret value for the database URL secret. URL-encode reserved characters in the username/password.
4. Apply the remaining Terraform configuration so ECS can retrieve the populated secret at task startup.

For the first dev bootstrap, the prerequisite resources can be applied as a staged operation (run from `infrastructure/terraform`):

```powershell
terraform apply `
  -var-file="enviroments/dev/terraform.tfvars" `
  -target=module.networking `
  -target=module.security_groups `
  -target=module.db `
  -target=aws_secretsmanager_secret.database_url
```

After entering the secret value in Secrets Manager, run a normal `terraform plan` and `terraform apply` with the same dev variable file. Review the plan before applying; targeted applies are only for this initial dependency bootstrap. Repeat the sequence with the prod variable file only when preparing prod.

ECS reads the secret when a task starts. If its value is changed later, deploy replacement tasks so they receive the new value.

The current first iteration uses the RDS master credentials because the application does not create or manage a separate database login. A later least-privilege improvement is to provision an application-specific database user and store that user's URL in this secret.

## Deployment sequence

1. Agree and implement the runtime contract, schema ownership, URL validation/code generation, and click-count semantics. Keep local Compose and LocalStack aligned with it.
2. Build each image reproducibly, run the application's checks, and publish versioned images to ECR.
3. Bootstrap remote Terraform state separately, with encryption, versioning, and locking; separate dev and prod state.
4. Provision VPC, subnets, routes, endpoints/egress, security groups, and log groups.
5. Provision RDS, managed master credentials, the application DB user, backups, SQS, and DLQ.
6. Provision ECR repositories and narrowly scoped ECS task/execution IAM roles.
7. Deploy ECS task definitions and services, then connect the ALB with correct health checks, HTTPS redirect, and listener routing.
8. Add GitHub OIDC CI/CD, image scanning, deployment alarms/circuit breaker, rollback, and operational alerts/runbooks.
9. Verify rollback, database restore, queue redrive, and environment teardown procedures; record results and decision updates.

## Known alignment work

The following Terraform connections have now been corrected:

- The root configuration calls the ECR module, uses its repository URLs, and provides one configurable image tag to the three task definitions. The dashboard repository spelling and missing worker repository output were corrected.
- Each ECS service now uses its matching task definition and image. The API receives its API security group, and each service runs in private subnets without a public IP.
- The ECS services are associated with their matching ALB target groups. Both target groups check `/healthz`; HTTP redirects to HTTPS; dashboard API paths route to the dashboard target group.
- Terraform creates a separate database URL secret, ECS injects it as `DATABASE_URL`, and the execution role can read that secret. The RDS-managed master secret remains separate for administrative credential recovery. Worker SQS IAM permissions are scoped to the main queue.
- The dashboard security group can reach PostgreSQL, and the ALB security group accepts HTTP for the HTTPS redirect.
- VPC endpoint security group ownership is inside the networking module, removing a module dependency cycle. Each interface endpoint is now declared once across the private subnets instead of being duplicated.

The following work remains before the tasks can run successfully in AWS:

- **Database URL secret value:** Terraform creates the secret metadata, but its value must be populated in Secrets Manager after the RDS endpoint and managed credentials exist and before ECS services are deployed.
- The task definitions still need logging configuration and appropriate container health checks.
- The worker's SQS receive/delete implementation is a stub, and its Go module does not currently include an AWS SDK. Infrastructure can grant queue permissions, but cannot make the worker consume messages.
- The dashboard routes are now reachable through the public ALB. Since the dashboard has no authentication, add an infrastructure access control layer or keep this route disabled before production.
- Review RDS deletion protection, backup retention, and final snapshot behavior for production.
- Compose uses fixed development credentials and disables PostgreSQL TLS. Keep those values local only; use local environment files that are not committed and production Secrets Manager credentials in AWS.

