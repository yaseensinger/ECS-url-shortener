variable "project_name" {
  type    = string
  default = "url-shortener"
}

variable "vpc_cidr" {
  type    = string
  default = "0.0.0.0/16"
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
variable "availability_zones" {
  type    = list(string)
  default = ["eu-west-1a", "eu-west-1b"]
}

variable "internet_gateway" {
  type    = bool
  default = true
}
variable "api_port" {
  type    = number
  default = 8080
}

variable "dashboard_port" {
  type    = number
  default = 8081
}
variable "region" {
  type    = string
  default = "eu-west-1"
}