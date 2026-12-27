locals {
  app_port = 3000
}

module "network" {
  source = "./modules/network"

  name = var.project
}

module "alb" {
  source = "./modules/alb"

  name        = var.project
  vpc_id      = module.network.vpc_id
  subnet_ids  = module.network.public_subnet_ids
  target_port = local.app_port
}

module "ecs" {
  source = "./modules/ecs"

  name                  = var.project
  region                = var.region
  vpc_id                = module.network.vpc_id
  subnet_ids            = module.network.public_subnet_ids
  alb_security_group_id = module.alb.security_group_id
  target_group_arn      = module.alb.target_group_arn
  container_port        = local.app_port
  min_tasks             = var.min_tasks
  max_tasks             = var.max_tasks
}

module "github_oidc" {
  source = "./modules/github-oidc"

  name                    = var.project
  github_repo             = var.github_repo
  ecr_repository_arn      = module.ecs.ecr_repository_arn
  ecs_service_arn         = module.ecs.service_arn
  task_execution_role_arn = module.ecs.task_execution_role_arn
}
