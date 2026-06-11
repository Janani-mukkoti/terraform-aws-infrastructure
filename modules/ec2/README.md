# EC2 Module

Launches one or more EC2 instances into a provided subnet and security group.
The AMI defaults to the latest Amazon Linux 2023 image (resolved from SSM), and
an optional IAM instance profile can be attached for SSM Session Manager or
other role-based access.

## Security defaults
- **IMDSv2 required** (`http_tokens = "required"`).
- **Encrypted gp3 root volume**, deleted on termination.
- **No public IP** by default (intended for private subnets).

## Usage
```hcl
module "app" {
  source = "../../modules/ec2"

  name               = "myapp-dev-app"
  instance_count     = 1
  instance_type      = "t3.micro"
  subnet_id          = module.vpc.private_subnet_ids[0]
  security_group_ids = [module.app_sg.security_group_id]

  # ami_id omitted -> latest Amazon Linux 2023 resolved from SSM

  tags = {
    Project     = "myapp"
    Environment = "dev"
  }
}
```

## Inputs
| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `name` | Name prefix for the instance(s). | `string` | n/a | yes |
| `instance_count` | Number of instances to launch. | `number` | `1` | no |
| `instance_type` | EC2 instance type. | `string` | `"t3.micro"` | no |
| `subnet_id` | Subnet to launch into. | `string` | n/a | yes |
| `security_group_ids` | Security group IDs to attach. | `list(string)` | n/a | yes |
| `ami_id` | Specific AMI; null = SSM latest AL2023. | `string` | `null` | no |
| `ssm_ami_parameter` | SSM parameter for default AMI. | `string` | AL2023 x86_64 | no |
| `iam_instance_profile` | Optional IAM instance profile. | `string` | `null` | no |
| `associate_public_ip_address` | Assign a public IP. | `bool` | `false` | no |
| `key_name` | Optional EC2 key pair. | `string` | `null` | no |
| `user_data` | Optional first-boot script. | `string` | `null` | no |
| `root_volume_size` | Root EBS size (GiB). | `number` | `20` | no |
| `root_volume_type` | Root EBS type. | `string` | `"gp3"` | no |
| `enable_detailed_monitoring` | Enable detailed monitoring. | `bool` | `false` | no |
| `enable_termination_protection` | Enable termination protection. | `bool` | `false` | no |
| `tags` | Common tags. | `map(string)` | `{}` | no |

## Outputs
| Name | Description |
|------|-------------|
| `instance_ids` | List of instance IDs. |
| `private_ips` | List of private IPs. |
| `public_ips` | List of public IPs (empty when none). |
| `ami_id` | AMI ID used. |
