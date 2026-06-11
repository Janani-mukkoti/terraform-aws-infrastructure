# Deployment Guide

Step-by-step instructions to deploy, operate, and tear down the `dev`
environment. All commands run from the `envs/dev` directory unless noted.

## 1. Prerequisites
- Terraform `>= 1.5` installed (`terraform version`).
- AWS credentials with permissions for VPC, EC2, S3, IAM, and SSM.
- Credentials exported to your shell, for example:
  ```bash
  export AWS_PROFILE=my-profile        # or
  export AWS_ACCESS_KEY_ID=...
  export AWS_SECRET_ACCESS_KEY=...
  export AWS_REGION=us-east-1
  ```

## 2. Configure variables
```bash
cd envs/dev
cp terraform.tfvars.example terraform.tfvars
```
Edit `terraform.tfvars` to suit your needs. Common settings:
- `region` — AWS region (default `us-east-1`).
- `vpc_cidr` / `az_count` — network size and AZ spread.
- `single_nat_gateway` — `true` (cheap) or `false` (one NAT per AZ, HA).
- `instance_type` — EC2 size (default `t3.micro`).
- `ssh_ingress_cidr` — restrict SSH; defaults to the VPC CIDR (no public SSH).

> `terraform.tfvars` is gitignored. Never commit real values or secrets.

## 3. (Optional) Configure remote state
For shared/team state, edit `backend.tf`:
1. Create an S3 bucket (versioned + encrypted) for state.
2. Create a DynamoDB table with a `LockID` (String) partition key for locking.
3. Uncomment the `backend "s3"` block and fill in the values.
4. Re-run `terraform init` and confirm the state migration prompt.

## 4. Initialize
```bash
terraform init
```
Downloads the AWS provider and initializes the modules.

## 5. Plan
```bash
terraform plan
```
Review the proposed changes. Expect a VPC, subnets, IGW, NAT gateway, route
tables, a security group with rules, one EC2 instance, and an S3 bucket.

## 6. Apply
```bash
terraform apply
```
Type `yes` to confirm. On success, inspect outputs:
```bash
terraform output
```

## 7. Verify (suggested checks)
- AWS Console → VPC: confirm subnets across AZs, IGW attached, NAT gateway up.
- EC2: instance running in a **private** subnet, no public IP, IMDSv2 required.
- S3: bucket shows versioning enabled, encryption on, "Block all public access".
- Capture screenshots for your portfolio (see `screenshots/README.md`).

## 8. Teardown
```bash
terraform destroy
```
Confirm with `yes`. If the S3 bucket is non-empty, either empty it first or set
`force_destroy = true` on the `s3` module and re-apply before destroying.

## CI/CD with GitHub Actions
The pipeline in `.github/workflows/terraform.yml`:
- **PR:** `fmt -check`, `init -backend=false`, `validate`, and a non-blocking
  `plan` (enable real plans by configuring AWS OIDC in the `plan` job).
- **Apply:** a manual-approval job gated by a protected `production`
  environment, **disabled by default**. Enable it only after wiring up a remote
  backend and AWS OIDC, and after adding required reviewers to the environment.
