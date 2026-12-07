variable "project_name" {
  description = "The name of the project"
  type        = string
}

variable "database_url_secret_arn" {
  description = "ARN of the Secrets Manager secret containing the full DATABASE_URL"
  type        = string
}

variable "sqs_queue_arn" {
  description = "The ARN of the SQS queue"
  type        = string
}
