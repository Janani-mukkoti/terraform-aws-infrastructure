# Usage: Composing the Modules

This guide shows how to assemble the modules into a new environment. The
`envs/dev` directory is a complete working example — copy it to bootstrap
`staging` or `prod`.

## Creating a new environment
```bash
cp -r envs/dev envs/staging
cd envs/staging
# Adjust variables/defaults (environment name, CIDR, sizes) and tfvars.
```
Update `variables.tf` defaults (or the `terraform.tfvars`) so `environment`,
`vpc_cidr`, and sizing reflect the new environment.

## Minimal composition example
```hcl
locals {
  common_tags = {
    Project     = "myapp"
    Environment = "staging"
    ManagedBy   = "terraform"
  }
}

module "vpc" {
  source             = "../../modules/vpc"
  name               = "myapp-staging"
  cidr               = "10.1.0.0/16"
  az_count           = 2
  single_nat_gateway = true
  tags               = local.common_tags
}

module "app_sg" {
  source      = "../../modules/security-groups"
  name        = "myapp-staging-app"
  description = "App SG"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = [
    {
      description = "HTTP from within VPC"
      ip_protocol = "tcp"
      from_port   = 80
      to_port     = 80
      cidr_ipv4   = "10.1.0.0/16"
    }
  ]

  tags = local.common_tags
}

module "app_ec2" {
  source             = "../../modules/ec2"
  name               = "myapp-staging-app"
  subnet_id          = module.vpc.private_subnet_ids[0]
  security_group_ids = [module.app_sg.security_group_id]
  instance_type      = "t3.small"
  tags               = local.common_tags
}

module "app_bucket" {
  source      = "../../modules/s3"
  bucket_name = "myapp-staging-artifacts-123456789012"
  tags        = local.common_tags
}
```

## Tips
- **Wiring:** pass outputs from one module into the inputs of the next
  (`module.vpc.vpc_id` → `module.app_sg.vpc_id`, etc.).
- **Tags:** define a single `common_tags` map and pass it to every module, or use
  the provider `default_tags` block (as `envs/dev/providers.tf` does).
- **Unique S3 names:** append the AWS account ID via `aws_caller_identity` so the
  globally-unique bucket name does not collide.
- **NAT cost:** keep `single_nat_gateway = true` for non-prod; use one NAT per AZ
  only where high availability of outbound traffic is required.
- **AMIs:** leave `ami_id` unset to always get the latest Amazon Linux 2023, or
  pin a specific AMI ID for reproducible builds.
