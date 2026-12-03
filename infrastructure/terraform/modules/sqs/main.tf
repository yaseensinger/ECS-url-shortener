resource "aws_sqs_queue" "main" {
  name = "${var.project_name}-analytics-queue"

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.ddl.arn
    maxReceiveCount     = 3
  })
}

resource "aws_sqs_queue" "ddl" {
  name = "${var.project_name}-analytics-dlq"
}