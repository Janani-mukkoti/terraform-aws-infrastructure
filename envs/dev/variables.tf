variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project name, used in resource names and the common tag map."
  type        = string
  default     = "portfolio-infra"
}

variable "environment" {
  description = "Environment name (e.g. dev, staging, prod)."
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of Availability Zones to spread subnets across."
  type        = number
  default     = 2
}

variable "single_nat_gateway" {
  description = "Use a single shared NAT gateway (cheaper) instead of one per AZ."
  type        = bool
  default     = true
}

variable "instance_type" {
  description = "EC2 instance type for the application instance."
  type        = string
  default     = "t3.micro"
}

variable "ssh_ingress_cidr" {
  description = "CIDR allowed to reach the app instance on SSH (port 22). Defaults to the VPC CIDR (no public SSH)."
  type        = string
  default     = "10.0.0.0/16"
}

variable "extra_tags" {
  description = "Additional tags merged into the common tag map."
  type        = map(string)
  default     = {}
}
