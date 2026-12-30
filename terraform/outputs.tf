output "application_url" {
  description = "HTTP URL for the demo service."
  value       = "http://${module.load_balancer.load_balancer_dns_name}"
}

output "ecs_cluster_name" {
  value = module.ecs_service.cluster_name
}

output "ecs_service_name" {
  value = module.ecs_service.service_name
}

output "log_group_name" {
  value = module.ecs_service.log_group_name
}

output "vpc_id" {
  value = module.network.vpc_id
}
