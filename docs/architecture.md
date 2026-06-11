# Architecture

This project provisions a small but realistic AWS footprint using composable
Terraform modules. The `envs/dev` composition wires the modules together; the
same modules can back additional environments (staging, prod) with different
inputs.

## Diagram
```mermaid
flowchart TB
    subgraph AWS["AWS Region (us-east-1)"]
        subgraph VPC["VPC 10.0.0.0/16"]
            IGW["Internet Gateway"]
            subgraph Public["Public Subnet(s)"]
                NAT["NAT Gateway"]
            end
            subgraph Private["Private Subnet(s)"]
                EC2["EC2 Instance<br/>(Amazon Linux 2023)"]
            end
            SG["Security Groups<br/>(ingress/egress rules)"]
        end
        S3["S3 Bucket<br/>(versioned, encrypted, private)"]
    end

    Internet(("Internet")) --> IGW
    IGW --> Public
    NAT --> IGW
    Private --> NAT
    SG -. protects .-> EC2
    EC2 -. reads/writes .-> S3
```
The Mermaid source also lives in [`../diagrams/architecture.mmd`](../diagrams/architecture.mmd).

## Components
### Networking (`modules/vpc`)
- A VPC with DNS support and hostnames enabled.
- Public and private subnets spread across `az_count` Availability Zones.
- An Internet Gateway; public subnets route `0.0.0.0/0` to it.
- NAT Gateway(s) in public subnets; private subnets route `0.0.0.0/0` through
  NAT for outbound-only internet access. A single shared NAT gateway is used by
  default to keep costs down (toggle with `single_nat_gateway`).

### Security groups (`modules/security-groups`)
- A reusable security group whose ingress/egress rules are passed as lists of
  objects, using the standalone `aws_vpc_security_group_*_rule` resources.
- Egress defaults to allow-all outbound when no rules are supplied.

### Compute (`modules/ec2`)
- One or more EC2 instances placed in a provided subnet (a private subnet in the
  dev composition) with attached security groups.
- AMI defaults to the latest Amazon Linux 2023 resolved from SSM Parameter
  Store; a specific AMI can be supplied.
- Security defaults: IMDSv2 required, encrypted gp3 root volume, no public IP.
- Optional IAM instance profile for SSM Session Manager / role-based access.

### Storage (`modules/s3`)
- An S3 bucket with versioning, server-side encryption (SSE-S3 or SSE-KMS), and
  a full public-access block.
- Optional lifecycle rule to expire noncurrent versions and abort incomplete
  multipart uploads.

## Data flow
1. The EC2 instance lives in a **private** subnet and has **no public IP**.
2. Outbound internet traffic (e.g. package updates) flows instance → NAT
   Gateway → Internet Gateway → internet.
3. Inbound traffic is constrained by the security group rules (SSH/HTTP scoped
   to the VPC CIDR by default).
4. The instance reads/writes the private S3 bucket over AWS APIs.

## State management
By default Terraform uses local state for a quick first run. For team use,
`envs/dev/backend.tf` documents an S3 + DynamoDB backend (versioned, encrypted
state with locking) — uncomment and configure it before `terraform init`.

## Tagging
A common tag map (`Project`, `Environment`, `ManagedBy`, plus any `extra_tags`)
is applied via the provider's `default_tags` so every taggable resource is
consistently labeled for cost allocation and ownership.
