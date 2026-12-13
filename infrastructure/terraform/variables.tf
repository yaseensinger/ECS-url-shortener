variable "aws_region" {
  type    = string
  default = "eu-west-2"
}
variable "certificate_arn" {
  type = string
}
variable "api_port" {
  type    = number
  default = 8080
}
variable "dashboard_port" {
  type    = number
  default = 3000
}
variable "project_name" {
  type    = string
  default = "url-shortener"
}
variable "image_tag" {
  description = "Immutable ECR tag used for all ECS service images"
  type        = string
  default     = "latest"
}
variable "db_username" {
  description = "Database username stored in Secrets Manager"
  type        = string
  sensitive   = true
}
variable "db_name" {
  description = "Database name"
  type        = string
}
variable "state" {
  description = "state file location"
  type = string
  
}