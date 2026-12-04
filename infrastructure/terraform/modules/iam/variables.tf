variable "project_name" {
  description = "The name of the project"
  type        = string
}

variable "db_secret_arn" {
  description = "The ARN of the database secret"
  type        = string
}

variable "sqs_queue_arn" {
  description = "The ARN of the SQS queue"
  type        = string
}