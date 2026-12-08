resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = var.database_subnet_ids


  tags = {
    Name = "${var.project_name}-db-subnet-group"
  }
}


resource "aws_db_instance" "main" {
  identifier        = "${var.project_name}-database"
  engine            = "postgres"
    engine_version    = "16"
  instance_class    = "db.t3.micro"
  allocated_storage = 20

  db_name                     = var.db_name
  username                    = var.db_user_name
  manage_master_user_password = true


  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.database_security_group_ids]

  multi_az            = true
  publicly_accessible = false
  skip_final_snapshot = true

}

resource "aws_secretsmanager_secret" "database_url" {
  name                    = "${var.project_name}/database-url"
  description             = "PostgreSQL connection URL injected into the URL shortener ECS tasks"
  recovery_window_in_days = 7
}

ephemeral "aws_secretsmanager_secret_version" "rds_master" {
  secret_id = aws_db_instance.main.master_user_secret[0].secret_arn
}

locals {
  rds_master_credentials = jsondecode(
    ephemeral.aws_secretsmanager_secret_version.rds_master.secret_string
  )

  database_url = "postgresql://${urlencode(local.rds_master_credentials["username"])}:${urlencode(local.rds_master_credentials["password"])}@${aws_db_instance.main.address}:${aws_db_instance.main.port}/${var.db_name}?sslmode=require"
}

resource "aws_secretsmanager_secret_version" "database_url" {
  secret_id                = aws_secretsmanager_secret.database_url.id
  secret_string_wo         = local.database_url
  secret_string_wo_version = 1
}