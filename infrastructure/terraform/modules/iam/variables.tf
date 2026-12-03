variable "project_name" {
  description = "The name of the project"
  type        = string
}

variable "secret_arn" {
  description = "The ARN of the secret"
  type        = string
}

variable "sqs_queue_arn" {

    description = "The url of the sqs qeue"
  type        = string
}