variable "project_name" {
  description = "Name used to identify load balancer resources."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC in which the load balancer and target group are created."
  type        = string
}

variable "public_subnets" {
  description = "Public subnet IDs used by the internet-facing load balancer."
  type        = list(string)
}

variable "tags" {
  description = "Tags to apply to load balancer resources."
  type        = map(string)
  default     = {}
}
