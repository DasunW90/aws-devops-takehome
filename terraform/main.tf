locals {
  common_tags = {
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}

module "network" {
  source       = "./modules/network"
  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
  tags         = local.common_tags
}

module "load_balancer" {
  source         = "./modules/load_balancer"
  project_name   = var.project_name
  vpc_id         = module.network.vpc_id
  public_subnets = module.network.public_subnet_ids
  tags           = local.common_tags
}

module "ecs_service" {
  source                 = "./modules/ecs_service"
  project_name           = var.project_name
  aws_region             = var.aws_region
  container_image        = var.container_image
  cluster_name           = "${var.project_name}-cluster"
  subnet_ids             = module.network.private_subnet_ids
  task_security_group_id = module.load_balancer.task_security_group_id
  target_group_arn       = module.load_balancer.target_group_arn
  tags                   = local.common_tags
}
