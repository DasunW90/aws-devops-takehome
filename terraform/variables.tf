variable "aws_region" {
  description = "AWS region for the demo."
  type        = string
  default     = "ca-central-1"
}

variable "project_name" {
  type    = string
  default = "remarcable"
}

variable "container_image" {
  description = "Public image for the demo. Replace with an immutable ECR image digest for real deployments."
  type        = string
  default     = "public.ecr.aws/docker/library/nginx:1.27"
}

variable "vpc_cidr" {
  type    = string
  default = "10.40.0.0/16"
}
