# Terraform AWS Infrastructure

Reusable, production-quality Terraform modules for standing up core AWS
infrastructure — networking (VPC), security groups, EC2 compute, and S3 storage
— plus a ready-to-deploy `dev` environment that wires the modules together and a
GitHub Actions pipeline that formats, validates, and plans the configuration on
every pull request. The modules are parameterized and composable so the same
building blocks can back multiple environments (dev/staging/prod).

## Architecture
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

## Skills / Tech
- **Terraform** (`>= 1.5`) — reusable modules, composition, remote-state pattern
- **AWS provider** (`~> 5.0`) — VPC, subnets, IGW, NAT, EC2, S3, IAM, SSM
- **AWS networking** — multi-AZ public/private subnets, route tables, NAT egress
- **Security best practices** — IMDSv2, encrypted EBS, private S3, least-privilege SGs
- **GitHub Actions** — fmt/validate/plan CI, gated manual-approval apply
- **Infrastructure as Code** — DRY modules, tagging strategy, version pinning

## Repository layout
```text
modules/
  vpc/                # VPC, subnets, IGW, NAT, route tables
  security-groups/    # Parameterized SG + ingress/egress rules
  ec2/                # EC2 instance(s) with SSM-resolved AMI
  s3/                 # Encrypted, versioned, private bucket
envs/
  dev/                # Composition wiring the modules together
.github/workflows/
  terraform.yml       # CI: fmt, validate, plan; gated apply (disabled)
docs/                 # Architecture, deployment, module & usage docs
diagrams/             # Mermaid source for the architecture diagram
```

## Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.5`
- An AWS account and credentials with permission to manage VPC/EC2/S3/IAM
- AWS credentials available to Terraform via one of:
  - environment variables (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, optional `AWS_SESSION_TOKEN`)
  - a named profile (`AWS_PROFILE`) / AWS SSO
  - GitHub Actions OIDC (for CI)

## Deploy / Run
> All commands run from `envs/dev`.

```bash
cd envs/dev

# 1. Provide variable values (never commit the real file).
cp terraform.tfvars.example terraform.tfvars
#   edit terraform.tfvars as needed (region, CIDR, instance type, ...)

# 2. Initialize providers/modules (local state by default).
terraform init

# 3. Review the execution plan.
terraform plan

# 4. Apply to create the infrastructure.
terraform apply
```

After apply, useful values are exposed as outputs:
```bash
terraform output           # all outputs
terraform output vpc_id    # a single output
```

### Continuous Integration
`.github/workflows/terraform.yml` runs on every pull request:
1. `terraform fmt -check -recursive`
2. `terraform init -backend=false`
3. `terraform validate`
4. `terraform plan` (best-effort; non-blocking until AWS OIDC is configured)

A separate **apply** job (manual approval via a protected `production`
environment) is included but **disabled by default**. See the comments in the
workflow for how to enable it safely.

## Teardown / Cleanup
```bash
cd envs/dev
terraform destroy
```
This removes every resource created by the configuration. If the S3 bucket
contains objects, set `force_destroy = true` on the `s3` module (or empty the
bucket first) before destroying.

## Cost notes
- **NAT Gateway** is the main cost driver (hourly charge + per-GB data
  processing). The dev environment uses a single shared NAT gateway
  (`single_nat_gateway = true`). Set `enable_nat_gateway = false` if private
  subnets do not need outbound internet access.
- **EC2** defaults to `t3.micro` (Free Tier eligible in many accounts).
- **S3** charges for storage and requests; versioning retains old object
  versions (a lifecycle rule expires them after 90 days).
- **Always run `terraform destroy`** when you are done to avoid ongoing charges.
- This repository is **build-only** — nothing here provisions live resources
  until *you* run `terraform apply` with your own credentials.

## Documentation
- [`docs/architecture.md`](docs/architecture.md) — design and component overview
- [`docs/deployment.md`](docs/deployment.md) — detailed deploy/teardown guide
- [`docs/modules.md`](docs/modules.md) — module catalog (inputs/outputs)
- [`docs/usage.md`](docs/usage.md) — composing the modules in new environments
- Each module has its own `README.md` under `modules/<name>/`.

## Resume bullet
> Provisioned enterprise AWS infrastructure using Terraform modules and automated deployments through GitHub Actions.

## License
[MIT](LICENSE) © 2026 Janani Mukkoti
