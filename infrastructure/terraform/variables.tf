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