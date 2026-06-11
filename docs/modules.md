# Module Catalog

Four reusable modules live under `modules/`. Each has its own `README.md` with
the full inputs/outputs tables — this page is a quick index.

## `modules/vpc`
Networking foundation: VPC, public + private subnets across AZs, Internet
Gateway, NAT Gateway(s), and route tables.
- **Key inputs:** `name`, `cidr`, `az_count`, `enable_nat_gateway`, `single_nat_gateway`, `tags`
- **Key outputs:** `vpc_id`, `public_subnet_ids`, `private_subnet_ids`, `nat_gateway_ids`
- Details: [`../modules/vpc/README.md`](../modules/vpc/README.md)

## `modules/security-groups`
A parameterized security group whose ingress/egress rules come from lists of
objects. Egress defaults to allow-all outbound.
- **Key inputs:** `name`, `vpc_id`, `ingress_rules`, `egress_rules`, `tags`
- **Key outputs:** `security_group_id`, `security_group_arn`
- Details: [`../modules/security-groups/README.md`](../modules/security-groups/README.md)

## `modules/ec2`
EC2 instance(s) in a provided subnet + security group, with an SSM-resolved
default AMI and an optional IAM instance profile.
- **Key inputs:** `name`, `subnet_id`, `security_group_ids`, `instance_type`, `ami_id`, `iam_instance_profile`, `tags`
- **Key outputs:** `instance_ids`, `private_ips`, `public_ips`
- Details: [`../modules/ec2/README.md`](../modules/ec2/README.md)

## `modules/s3`
A secure S3 bucket: versioning, encryption, public-access block, optional
lifecycle rule.
- **Key inputs:** `bucket_name`, `versioning_enabled`, `kms_key_arn`, `lifecycle_enabled`, `tags`
- **Key outputs:** `bucket_name`, `bucket_arn`
- Details: [`../modules/s3/README.md`](../modules/s3/README.md)

## Conventions shared by all modules
- `required_version = ">= 1.5"`, AWS provider `~> 5.0` (pinned per module).
- Every module accepts a `tags` map and merges it onto a `Name` tag.
- Sensible, security-minded defaults; no hardcoded secrets.
