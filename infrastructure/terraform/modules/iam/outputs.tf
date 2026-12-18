output "dashboard_task_role_arn" {

  description = "ARN of the dashboard task role"
  value       = aws_iam_role.dashboard_task_role.arn

}

output "api_task_role_arn" {

  description = "ARN of the API task role"
  value       = aws_iam_role.api_task_role.arn

}

output "worker_task_role_arn" {

  description = "ARN of the worker task role"
  value       = aws_iam_role.worker_task_role.arn

}

output "frontend_task_role_arn" {

  description = "ARN of the worker task role"
  value       = aws_iam_role.frontend_task_role.arn

}

output "ecs_execution_role_arn" {

  description = "ARN of the ECS execution role"
  value       = aws_iam_role.ecs_execution_role.arn

}

