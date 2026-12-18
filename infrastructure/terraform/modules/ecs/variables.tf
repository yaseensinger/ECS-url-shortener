variable "project_name" {
  description = "The name of the project"
  type        = string
}


variable "sqs_queue_url" {
  description = "The URL for the SQS queue"
  type        = string
}
#ports
variable "api_port" {
  description = "The port for the API"
  type        = number
}

variable "dashboard_port" {
  description = "The port for the dashboard"
  type        = number
}

variable "frontend_port" {
  description = "The port for the frontend"
  type        = number
}
#subnet ids
variable "private_subnet_ids" {
  description = "List of private subnet IDs"
  type        = list(string)
}
#target group arns

variable "api_target_group_arn" {
  description = "The ARN of the API target group"
  type        = string
}

variable "dashboard_target_group_arn" {
  description = "The ARN of the dashboard target group"
  type        = string
}

variable "frontend_target_group_arn" {
  description = "The ARN of the dashboard target group"
  type        = string
}
#images
variable "api_image" {
  type = string
}

variable "worker_image" {
  type = string
}

variable "dashboard_image" {
  type = string
}

variable "frontend_image" {
  type = string
}
#sg ids
variable "api_security_group_id" {
  description = "The security group ID for the API"
  type        = string
}

variable "dashboard_security_group_id" {
  description = "The security group ID for the dashboard"
  type        = string
}

variable "worker_security_group_id" {
  description = "The security group ID for the worker"
  type        = string
}
variable "frontend_security_group_id" {
  description = "The security group ID for the frontend"
  type        = string
}


#role arns
variable "api_task_role_arn" {
  description = "ARN of the API task role"
  type        = string
}

variable "worker_task_role_arn" {
  description = "ARN of the worker task role"
  type        = string
}
variable "dashboard_task_role_arn" {
  description = "ARN of the dashboard task role"
  type        = string
}
variable "frontend_task_role_arn" {
  description = "ARN of the frontend task role"
  type        = string
}


variable "ecs_execution_role_arn" {
  description = "ARN of the ECS task execution role"
  type        = string
}

variable "database_url_secret_arn" {
  description = "ARN of the Secrets Manager secret containing the full DATABASE_URL"
  type        = string
}
