output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_alb.main.arn
}

output "alb_dns_name" {
  description = "DNS hostname of the Application Load Balancer"
  value       = aws_alb.main.dns_name
}

output "api_target_group_arn" {
  description = "ARN of the API target group"
  value       = aws_lb_target_group.api.arn
}

output "dashboard_target_group_arn" {
  description = "ARN of the dashboard target group"
  value       = aws_lb_target_group.dashboard.arn
}

output "frontend_target_group_arn" {
  value = aws_lb_target_group.frontend.arn
}