variable "project_name" {
  description = "Name used to identify project resources."
  type        = string
}

variable "cluster_name" {
  description = "Name of the ECS cluster."
  type        = string
}

variable "aws_region" {
  description = "AWS region in which ECS resources and CloudWatch logs are created."
  type        = string
}

variable "container_image" {
  description = "Container image URI deployed in the ECS task definition."
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs used by the ECS tasks."
  type        = list(string)
}

variable "task_security_group_id" {
  description = "Security group ID attached to the ECS tasks."
  type        = string
}

variable "target_group_arn" {
  description = "ARN of the load balancer target group for the ECS service."
  type        = string
}

variable "task_cpu" {
  description = "CPU units allocated to each ECS task."
  type        = number
  default     = 256
}

variable "task_memory" {
  description = "Memory in MiB allocated to each ECS task."
  type        = number
  default     = 512
}

variable "min_capacity" {
  description = "Minimum number of ECS tasks and initial desired task count."
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum number of ECS tasks allowed by application auto scaling."
  type        = number
  default     = 6
}

variable "cpu_target" {
  description = "Target average CPU utilization percentage for ECS service scaling."
  type        = number
  default     = 60
}

variable "memory_target" {
  description = "Target average memory utilization percentage for ECS service scaling."
  type        = number
  default     = 70
}

variable "tags" {
  description = "Tags to apply to ECS and related resources."
  type        = map(string)
  default     = {}
}
