resource "aws_alb" "main" {

  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb-sg.id]
  subnets            = var.public_subnet_ids

    tags = {
        Name = "${var.project_name}-alb"
    }
}
