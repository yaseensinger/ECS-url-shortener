output "api_repository_url" {
  description = "ECR repository URL for the API"
  value       = aws_ecr_repository.api.repository_url
}

output "dashboard_repository_url" {
  description = "ECR repository URL for the dashboard"
  value       = aws_ecr_repository.dashboard.repository_url
}

output "worker_repository_url" {
  description = "ECR repository URL for the worker"
  value       = aws_ecr_repository.worker.repository_url
}

output "frontend_repository_url" {
  description = "ECR repository URL for the frontend"
  value       = aws_ecr_repository.frontend.repository_url
}
