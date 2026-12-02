module "alb" {
  source = "./modules/alb"

  project_name          = var.project_name
  vpc_id                = module.networking.vpc_id
  public_subnet_ids     = module.networking.public_subnet_ids
  alb_security_group_id = module.networking.alb_security_group_id
  certificate_arn       = var.certificate_arn
  api_port              = var.api_port
  dashboard_port        = var.dashboard_port
  
}

module "networking" {
  source         = "./modules/networking"
  project_name   = var.project_name
  dashboard_port = var.dashboard_port
  api_port       = var.api_port
}

module "secrets" {
  source       = "./modules/secrets"
  project_name = var.project_name
}
