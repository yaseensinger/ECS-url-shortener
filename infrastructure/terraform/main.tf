module "alb" {
  source = "./modules/alb"

  project_name          = var.project_name
  vpc_id                = module.networking.vpc_id
  public_subnet_ids     = module.networking.public_subnet_ids
  alb_security_group_id = module.security_groups.alb_security_group_id
  certificate_arn       = var.certificate_arn
  api_port              = var.api_port
  dashboard_port        = var.dashboard_port

}

module "ecr" {
  source       = "./modules/ecr"
  project_name = var.project_name
}

module "networking" {
  source       = "./modules/networking"
  project_name = var.project_name
  aws_region   = var.aws_region

}
module "sqs" {
  source       = "./modules/sqs"
  project_name = var.project_name
}


module "iam" {
  source                  = "./modules/iam"
  project_name            = var.project_name
  sqs_queue_arn           = module.sqs.sqs_queue_arn
  database_url_secret_arn = module.db.database_url_secret_arn
}


module "ecs" {
  source = "./modules/ecs"

  depends_on = [module.iam]

  dashboard_port = var.dashboard_port
  api_port       = var.api_port
  frontend_port  = var.frontend_port

  api_target_group_arn       = module.alb.api_target_group_arn
  dashboard_target_group_arn = module.alb.dashboard_target_group_arn
  frontend_target_group_arn  = module.alb.frontend_target_group_arn

  project_name    = var.project_name
  api_image       = "${module.ecr.api_repository_url}:${var.image_tag}"
  worker_image    = "${module.ecr.worker_repository_url}:${var.image_tag}"
  dashboard_image = "${module.ecr.dashboard_repository_url}:${var.image_tag}"
  frontend_image  = "${module.ecr.frontend_repository_url}:${var.image_tag}"

  api_task_role_arn       = module.iam.api_task_role_arn
  dashboard_task_role_arn = module.iam.dashboard_task_role_arn
  worker_task_role_arn    = module.iam.worker_task_role_arn
  frontend_task_role_arn  = module.iam.frontend_task_role_arn
  ecs_execution_role_arn  = module.iam.ecs_execution_role_arn

  api_security_group_id       = module.security_groups.api_security_group_id
  dashboard_security_group_id = module.security_groups.dashboard_security_group_id
  worker_security_group_id    = module.security_groups.worker_security_group_id
  frontend_security_group_id  = module.security_groups.frontend_security_group_id
  private_subnet_ids          = module.networking.private_subnet_ids

  sqs_queue_url = module.sqs.sqs_queue_url

  database_url_secret_arn = module.db.database_url_secret_arn

}
module "db" {
  source                      = "./modules/db"
  db_name                     = var.db_name
  db_user_name                = var.db_username
  project_name                = var.project_name
  database_subnet_ids         = module.networking.database_subnet_ids
  database_security_group_ids = module.security_groups.database-sg-ids

}

module "security_groups" {
  source         = "./modules/security_groups"
  project_name   = var.project_name
  api_port       = var.api_port
  dashboard_port = var.dashboard_port
  vpc_id         = module.networking.vpc_id
  frontend_port  = var.frontend_port

}