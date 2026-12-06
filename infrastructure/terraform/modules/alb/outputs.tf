output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_alb.main.arn
}

output "api_target_group_arn" {
  description = "ARN of the API target group"
  value       = aws_lb_target_group.api.arn
}

output "dashboard_target_group_arn" {
  description = "ARN of the dashboard target group"
  value       = aws_lb_target_group.dashboard.arn
}
