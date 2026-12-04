output "sqs_queue_url" {
  description = "url of the sqs Queue"
  value       = aws_sqs_queue.main.url
}

output "sqs_queue_arn" {
  description = "arn of the sqs Queue"
  value       = aws_sqs_queue.main.arn
}