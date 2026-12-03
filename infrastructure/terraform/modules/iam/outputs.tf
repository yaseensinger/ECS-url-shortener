output "dashboard_task_role" {

  description = "dashboard task role arn"
  value       = aws_iam_role.dashboard_task_role.arn

}

output "api_task_role" {

  description = "dashboard task role arn"
  value       = aws_iam_role.api_task_role.arn

}

output "worker_task_role" {

  description = "worker task role arn"
  value       = aws_iam_role.worker_task_role.arn

}


output "ecs_execution_role" {

  description = "ecs execution role arn"
  value       = aws_iam_role.ecs_execution_role.arn

}

