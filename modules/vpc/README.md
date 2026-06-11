# VPC Module

Creates a production-style VPC with public and private subnets spread across
multiple Availability Zones, an Internet Gateway, and NAT Gateway(s) for
private-subnet egress.

## What it creates
- 1 VPC (DNS support + hostnames enabled)
- `az_count` public subnets (auto-assign public IP) + a shared public route table → IGW
- `az_count` private subnets + one private route table per AZ → NAT Gateway
- 1 Internet Gateway
- 1 NAT Gateway (default) or one per AZ (set `single_nat_gateway = false`)

## Usage
```hcl
module "vpc" {
  source = "../../modules/vpc"

  name               = "myapp-dev"
  cidr               = "10.0.0.0/16"
  az_count           = 2
  enable_nat_gateway = true
  single_nat_gateway = true

  tags = {
    Project     = "myapp"
    Environment = "dev"
  }
}
```

## Inputs
| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `name` | Name prefix for the VPC and child resources. | `string` | n/a | yes |
| `cidr` | CIDR block for the VPC. | `string` | `"10.0.0.0/16"` | no |
| `az_count` | Number of AZs to spread subnets across (1–4). | `number` | `2` | no |
| `subnet_newbits` | Extra prefix bits used when carving subnets. | `number` | `8` | no |
| `enable_nat_gateway` | Create NAT gateway(s) for private egress. | `bool` | `true` | no |
| `single_nat_gateway` | Use a single shared NAT gateway instead of one per AZ. | `bool` | `true` | no |
| `tags` | Common tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs
| Name | Description |
|------|-------------|
| `vpc_id` | ID of the created VPC. |
| `vpc_cidr` | CIDR block of the VPC. |
| `public_subnet_ids` | List of public subnet IDs. |
| `private_subnet_ids` | List of private subnet IDs. |
| `availability_zones` | AZs the subnets were created in. |
| `nat_gateway_ids` | List of NAT gateway IDs. |
| `internet_gateway_id` | ID of the Internet Gateway. |

## Cost note
NAT Gateways are billed per hour plus per-GB data processed. For non-production
environments keep `single_nat_gateway = true`, or set `enable_nat_gateway = false`
if private subnets do not need outbound internet access.
