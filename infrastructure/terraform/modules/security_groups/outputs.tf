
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
output "frontend_security_group_id" {
  description = "The ID of the frontend security group"
  value       = aws_security_group.frontend-sg.id
}
output "alb_security_group_id" {
  description = "The ID of the ALB security group"
  value       = aws_security_group.alb-sg.id
}

output "database-sg-ids" {
  description = "value"
  value       = aws_security_group.database-sg.id
}

