resource "aws_secretsmanager_secret" "database_secret" {
  name        = "${var.project_name}-database-secret"
  description = "Database secret for ${var.project_name}"
}

resource "aws_secretsmanager_secret_version" "database_secret" {
  secret_id = aws_secretsmanager_secret.database_secret.id

  secret_string = jsonencode({
    db_username = var.db_username
    db_password = var.db_password
  })
}