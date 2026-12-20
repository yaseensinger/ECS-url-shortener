# URL Shortener on AWS ECS

A URL shortener with a web interface and click analytics, deployed on AWS using Terraform and Amazon ECS Fargate.

Users can submit a destination URL, receive a short link and open that link to be redirected to the original destination. The interface also lets users look up link statistics and view an overview of clicks and links.

The application includes a Python API, a Go dashboard API, a Go analytics worker and a static frontend served by NGINX. PostgreSQL stores URL mappings and analytics data in the AWS deployment.

## Infrastructure overview

Terraform defines separate dev and prod environments. Each environment runs its containers on ECS Fargate. An Application Load Balancer (ALB) routes frontend requests to NGINX, dashboard requests to the Go dashboard and API requests to the Python service. SQS is intended to deliver click events to the worker.

![Existing architecture diagram](documentation/Untitled%20Diagram.jpg)
