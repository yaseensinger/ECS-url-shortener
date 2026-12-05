variable "project_name" {
  type    = string
  default = "url-shortener"
}
variable "db_user_name" {
  description = "Database username stored in Secrets Manager"
  type        = string
  sensitive   = true
}
variable "db_password" {
  description = "Database password stored in Secrets Manager"
  type        = string
  sensitive   = true
}

variable "db_name" {
  description = "Database name"
  type        = string
  sensitive   = true
}

variable "database_subnet_ids" {
  description = "subnet ids for the databse sbunets"
  type        = list(string)
}
variable "database_security_group_ids" {
  
}