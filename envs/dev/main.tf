###############################################################################
# Dev environment composition
#
# Wires the reusable modules together:
#   VPC  ->  Security Group  ->  EC2 (in a private subnet)
#                            +->  S3 bucket
###############################################################################

# Used to build a globally-unique S3 bucket name (account ID suffix).
data "aws_caller_identity" "current" {}

locals {
  # Common name prefix and tag map applied across all resources.
  name_prefix = "${var.project}-${var.environment}"

  common_tags = merge(
    {
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "terraform"
    },
    var.extra_tags,
  )
}

###############################################################################
# Networking
###############################################################################
module "vpc" {
  source = "../../modules/vpc"

  name               = local.name_prefix
  cidr               = var.vpc_cidr
  az_count           = var.az_count
  enable_nat_gateway = true
  single_nat_gateway = var.single_nat_gateway

  tags = local.common_tags
}

###############################################################################
# Security group for the application instance
###############################################################################
module "app_sg" {
  source = "../../modules/security-groups"

  name        = "${local.name_prefix}-app"
  description = "Application instance security group"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = [
    {
      description = "SSH from the allowed CIDR (defaults to within the VPC)"
      ip_protocol = "tcp"
      from_port   = 22
      to_port     = 22
      cidr_ipv4   = var.ssh_ingress_cidr
    },
    {
      description = "HTTP from within the VPC"
      ip_protocol = "tcp"
      from_port   = 80
      to_port     = 80
      cidr_ipv4   = var.vpc_cidr
    }
  ]

  # egress_rules omitted -> module defaults to allow-all outbound.

  tags = local.common_tags
}

###############################################################################
# Application EC2 instance (placed in the first private subnet)
###############################################################################
module "app_ec2" {
  source = "../../modules/ec2"

  name               = "${local.name_prefix}-app"
  instance_count     = 1
  instance_type      = var.instance_type
  subnet_id          = module.vpc.private_subnet_ids[0]
  security_group_ids = [module.app_sg.security_group_id]

  # ami_id omitted -> latest Amazon Linux 2023 resolved via SSM.
  associate_public_ip_address = false

  tags = local.common_tags
}

###############################################################################
# Application S3 bucket (account ID suffix keeps the name globally unique)
###############################################################################
module "app_bucket" {
  source = "../../modules/s3"

  bucket_name        = "${local.name_prefix}-artifacts-${data.aws_caller_identity.current.account_id}"
  versioning_enabled = true
  lifecycle_enabled  = true

  tags = local.common_tags
}
