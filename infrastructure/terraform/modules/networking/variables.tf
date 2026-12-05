variable "project_name" {
  type = string
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
variable "private_subnets" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}
variable "public_subnets" {
  type    = list(string)
  default = ["10.0.11.0/24", "10.0.12.0/24"]
}
variable "database_subnets" {
  type    = list(string)
  default = ["10.0.21.0/24", "10.0.22.0/24"]
}
variable "api_port" {
  type = number
}

variable "dashboard_port" {
  type = number
}
variable "aws_region" {
  description = "AWS region used for regional VPC endpoints"
  type        = string
}
variable "vpc_endpoint_security_group_id" {
  type = string
}