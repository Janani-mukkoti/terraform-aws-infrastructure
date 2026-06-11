# Security Groups Module

Creates a single security group in a VPC and attaches ingress/egress rules from
parameterized lists. Rules use the modern standalone
`aws_vpc_security_group_ingress_rule` / `aws_vpc_security_group_egress_rule`
resources so individual rules can change without recreating the group.

## Behavior
- If `egress_rules` is empty, a default **allow-all outbound** rule is created.
- Set `ip_protocol = "-1"` to match all protocols/ports (`from_port`/`to_port`
  are then ignored).
- Provide exactly one source per rule: `cidr_ipv4`, `cidr_ipv6`, or
  `referenced_security_group_id`.

## Usage
```hcl
module "app_sg" {
  source = "../../modules/security-groups"

  name        = "myapp-dev-app"
  description = "Application security group"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = [
    {
      description = "Allow SSH from within the VPC"
      ip_protocol = "tcp"
      from_port   = 22
      to_port     = 22
      cidr_ipv4   = "10.0.0.0/16"
    },
    {
      description = "Allow HTTPS from anywhere"
      ip_protocol = "tcp"
      from_port   = 443
      to_port     = 443
      cidr_ipv4   = "0.0.0.0/0"
    }
  ]

  # egress_rules omitted -> defaults to allow-all outbound

  tags = {
    Project     = "myapp"
    Environment = "dev"
  }
}
```

## Inputs
| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `name` | Name of the security group. | `string` | n/a | yes |
| `description` | Description of the group's purpose. | `string` | `"Managed by Terraform"` | no |
| `vpc_id` | VPC in which to create the group. | `string` | n/a | yes |
| `ingress_rules` | List of ingress rule objects. | `list(object)` | `[]` | no |
| `egress_rules` | List of egress rule objects (empty = allow all outbound). | `list(object)` | `[]` | no |
| `tags` | Common tags. | `map(string)` | `{}` | no |

### Rule object schema
| Field | Type | Notes |
|-------|------|-------|
| `description` | `string` | Optional. |
| `ip_protocol` | `string` | Required. `tcp`, `udp`, `icmp`, or `-1` for all. |
| `from_port` | `number` | Optional (ignored when `ip_protocol = "-1"`). |
| `to_port` | `number` | Optional (ignored when `ip_protocol = "-1"`). |
| `cidr_ipv4` | `string` | Optional source CIDR. |
| `cidr_ipv6` | `string` | Optional source IPv6 CIDR. |
| `referenced_security_group_id` | `string` | Optional source SG. |

## Outputs
| Name | Description |
|------|-------------|
| `security_group_id` | ID of the created security group. |
| `security_group_arn` | ARN of the created security group. |
| `security_group_name` | Name of the created security group. |
