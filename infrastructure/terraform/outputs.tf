
output "database_url_secret_arn" {
  description = "Secrets Manager ARN injected into ECS containers as DATABASE_URL"
  value       = module.db.database_url_secret_arn
}

output "rds_master_secret_arn" {
  description = "RDS-managed master credentials secret ARN"
  value       = module.db.rds_master_secret_arn
}

output "alb_dns_name" {
  description = "DNS hostname of the Application Load Balancer"
  value       = module.alb.alb_dns_name
}
