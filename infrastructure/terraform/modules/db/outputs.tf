
output "database_url_secret_arn" {
  description = "Secrets Manager ARN containing the PostgreSQL connection URL"
  value       = aws_secretsmanager_secret.database_url.arn
}

output "rds_master_secret_arn" {
  description = "RDS-managed master credentials secret ARN"
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}