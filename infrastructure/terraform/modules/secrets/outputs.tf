output "db_secret_arn" {
  description = "arn of the db secret"
  value       = aws_secretsmanager_secret.database_secret.arn
}
