# AWS URL Shortener — Infrastructure Build Notes

**AWS Region:** `eu-west-2` (London)  
**AWS Account:** `430758392527`  
**Deployment:** ECS Fargate, Docker, PostgreSQL, Redis, SQS and ALB

---

## VPC

**Resource:** VPC  
**Name:** `url-shortener-vpc`  
**CIDR:** `10.0.0.0/16`

### Subnets

| Subnet | CIDR | Purpose |
|---|---|---|
| Public subnet 1 | `10.0.1.0/24` | Load balancer |
| Public subnet 2 | `10.0.2.0/24` | Load balancer |
| Private app subnet 1 | `10.0.11.0/24` | ECS services |
| Private app subnet 2 | `10.0.12.0/24` | ECS services |
| Private DB subnet 1 | `10.0.21.0/24` | RDS |
| Private DB subnet 2 | `10.0.22.0/24` | RDS |

- Two Availability Zones.
- No NAT Gateways.
- Internet Gateway for public subnets.
- Private route tables for application and database subnets.

### VPC Endpoints

Created endpoints to allow private resources to access AWS services without NAT.

- ECR API
- ECR Docker
- CloudWatch Logs
- Secrets Manager
- SQS
- S3 Gateway endpoint

---

## Security Groups

| Security group | Purpose | Inbound |
|---|---|---|
| `url-shortener-alb-sg` | Load balancer | HTTP 80 |
| `url-shortener-api-sg` | API container | TCP 8000 from ALB |
| `url-shortener-dashboard-sg` | Dashboard container | TCP 8081 from ALB |
| `url-shortener-worker-sg` | Worker container | TCP 8090 for health check if required |
| `url-shortener-rds-sg` | PostgreSQL | TCP 5432 from API, Worker and Dashboard |
| `url-shortener-redis-sg` | Redis | Redis port 6379 from application services |
| `url-shortener-vpce-sg` | VPC endpoints | HTTPS 443 from ECS task security groups |

---

## Container Registry — ECR

Created three ECR repositories to store Docker images.

| Repository | Image |
|---|---|
| `url-shortener-api` | Python FastAPI |
| `url-shortener-worker` | Go worker |
| `url-shortener-dashboard` | Go dashboard |

Build and push each Docker image to its corresponding ECR repository.

---

## Database — RDS PostgreSQL

**Resource:** RDS PostgreSQL  
**Name:** `url-shortener-db`

- Engine: PostgreSQL
- Database name: `postgres`
- Master username: `postgres`
- Port: `5432`
- VPC: `url-shortener-vpc`
- Security group: `url-shortener-rds-sg`
- Private database subnets.
- Credentials stored in Secrets Manager.

**Endpoint:**

`url-shortener-db.cte4qkmasdvu.eu-west-2.rds.amazonaws.com`

Record the instance class, engine version and storage configuration from AWS when recreating.

---

## Cache — ElastiCache Redis

**Resource:** ElastiCache Redis

- Security group: `url-shortener-redis-sg`
- Port: `6379`
- Deployed inside the VPC.
- Used for caching URL data.

Record the exact replication group name, node configuration and endpoint from AWS.

---

## Message Queue — SQS

**Main queue:** `url-shortener-sqs`

**Queue URL:**

`https://sqs.eu-west-2.amazonaws.com/430758392527/url-shortener-sqs`

**Queue ARN:**

`arn:aws:sqs:eu-west-2:430758392527:url-shortener-sqs`

- Main queue created.
- Dead-letter queue (DLQ) created.
- API publishes click events.
- Worker is intended to consume click events.

Record the DLQ name, visibility timeout and retention settings.

---

##  Secrets Manager

**Secret name:** `db-cred-BKY42Q`

Stores the database connection string as the `DATABASE_URL` key.

Used by ECS tasks to access PostgreSQL without hardcoding credentials in Docker images.

---

## IAM Roles

### ECS execution role

`url-shortener-ecs-execution-role`

- `AmazonECSTaskExecutionRolePolicy`
- Permission to retrieve the database secret from Secrets Manager.

### API task role

`url-shortener-api-task-role`

- `sqs:SendMessage`
- Access to the URL shortener SQS queue.

### Worker task role

`url-shortener-worker-task-role` (record exact role name from AWS)

- `sqs:ReceiveMessage`
- `sqs:DeleteMessage`
- `sqs:GetQueueAttributes`
- `sqs:ChangeMessageVisibility`

Dashboard does not currently require AWS service permissions in its application code.

---

## ECS — Fargate

**Cluster:** `url-shortener-redis`

Three services are deployed using Fargate.

### API service

- Image: `url-shortener-api`
- Container port: `8000`
- Protocol: HTTP
- Environment: `DATABASE_URL`, `SQS_QUEUE_URL`
- Uses ECS task role for SQS publishing.
- Connected to PostgreSQL.
- Exposes `/healthz`, `/shorten` and short-link redirect routes.

### Worker service

- Image: `url-shortener-worker`
- Health check port: `8090`
- Environment: `DATABASE_URL`, `SQS_QUEUE_URL`
- Connected to PostgreSQL and SQS.
- Intended to process click events and update analytics tables.

**Important:** The worker's SQS receiving implementation still needs completing and testing. The queue receiving messages only confirms that the API is publishing successfully.

### Dashboard service

- Service: `url-shortener-dashboard-service-u5n8e8rm`
- Image: `url-shortener-dashboard`
- Container port: `8081`
- Environment: `PORT=8081` (optional; code defaults to 8081)
- Environment secret: `DATABASE_URL`
- Health check: `/healthz`
- Connected to PostgreSQL.

Dashboard endpoints:
- `/healthz`
- `/summary`
- `/recent`
- `/top`
- `/url/{code}`

---

## Application Load Balancer

**Resource:** Application Load Balancer  
**Name:** `url-shortener-lb`

**DNS:**

`url-shortener-lb-448732990.eu-west-2.elb.amazonaws.com`

- Internet-facing.
- Deployed across public subnets.
- Security group: `url-shortener-alb-sg`.
- One HTTP listener on port `80`.

### Target groups

| Target group | Protocol | Port | Health check |
|---|---|---:|---|
| API target group | HTTP | 8000 | `/healthz` |
| Dashboard target group | HTTP | 8081 | `/healthz` |

- Target type: IP (required for Fargate awsvpc networking).
- ECS services automatically register their running tasks.

### Listener rules

- Dashboard paths `/summary`, `/recent`, `/top`, `/url/*` → Dashboard target group.
- Remaining API routes → API target group.

---

## 11. AWS WAF

**Not created yet.**

Planned:
- One regional Web ACL.
- Associate with `url-shortener-lb`.
- AWS Managed Common Rule Set.
- Known Bad Inputs Rule Set.
- Amazon IP Reputation List.

---

## 12. Public URL

**Application entry point:**

`http://url-shortener-lb-448732990.eu-west-2.elb.amazonaws.com`

All API and dashboard traffic enters through this load balancer.
