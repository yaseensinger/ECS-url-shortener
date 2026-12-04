output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}
# subnet outputs
output "public_subnet_ids" {
  description = "The IDs of the public subnets"
  value       = aws_subnet.public[*].id
}
output "private_subnet_ids" {
  description = "The IDs of the private subnets"
  value       = aws_subnet.private[*].id
}
output "database_subnet_ids" {
  description = "The IDs of the database subnets"
  value       = aws_subnet.database[*].id
}

# security group outputs
output "api_security_group_id" {
  description = "The ID of the API security group"
  value       = aws_security_group.api-sg.id
}
output "worker_security_group_id" {
  description = "The ID of the worker security group"
  value       = aws_security_group.worker-sg.id
}
output "dashboard_security_group_id" {
  description = "The ID of the dashboard security group"
  value       = aws_security_group.dashboard-sg.id
}
output "alb_security_group_id" {
  description = "The ID of the ALB security group"
  value       = aws_security_group.alb-sg.id
}

output "vpc_endpoint_security_group_id" {
  description = "The ID of the VPC endpoint security group"
  value       = aws_security_group.vpc-endpoint-sg.id
}
