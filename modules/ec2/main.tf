###############################################################################
# EC2 Module
#
# Launches one or more EC2 instances into a provided subnet + security group.
# By default the AMI is resolved from the SSM Parameter Store (latest Amazon
# Linux 2023), but a specific AMI ID can be supplied to override it.
# An optional IAM instance profile can be attached for SSM/role-based access.
###############################################################################

# Resolve the latest Amazon Linux 2023 AMI from SSM when no AMI is provided.
# Using SSM avoids hardcoding AMI IDs that change per-region and over time.
data "aws_ssm_parameter" "al2023" {
  count = var.ami_id == null ? 1 : 0
  name  = var.ssm_ami_parameter
}

locals {
  ami_id = var.ami_id != null ? var.ami_id : data.aws_ssm_parameter.al2023[0].value
}

resource "aws_instance" "this" {
  count = var.instance_count

  ami           = local.ami_id
  instance_type = var.instance_type
  subnet_id     = var.subnet_id

  # Security groups are passed as a list of IDs (VPC-scoped).
  vpc_security_group_ids = var.security_group_ids

  # Optional IAM instance profile (e.g. for SSM Session Manager access).
  iam_instance_profile = var.iam_instance_profile

  # Public IPs are opt-in; instances in private subnets should leave this false.
  associate_public_ip_address = var.associate_public_ip_address

  key_name                = var.key_name
  user_data               = var.user_data
  monitoring              = var.enable_detailed_monitoring
  disable_api_termination = var.enable_termination_protection

  # Require IMDSv2 (token-based metadata) as a security best practice.
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = var.root_volume_type
    encrypted             = true
    delete_on_termination = true
  }

  tags = merge(var.tags, {
    Name = var.instance_count > 1 ? "${var.name}-${count.index}" : var.name
  })
}
