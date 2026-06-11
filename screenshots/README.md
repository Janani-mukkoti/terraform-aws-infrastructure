# Screenshots

Capture these after running `terraform apply` to showcase the deployed
infrastructure in your portfolio. Save images in this folder and reference them
from the top-level `README.md` if desired.

Suggested screenshots:
1. **Terraform apply output** — the `Apply complete!` summary with resource
   counts and outputs.
2. **VPC resource map** — AWS Console → VPC → Resource map showing subnets,
   route tables, IGW, and NAT gateway.
3. **Subnets list** — public and private subnets spread across two AZs.
4. **EC2 instance details** — instance running in a private subnet, no public
   IP, IMDSv2 set to "Required".
5. **Security group rules** — inbound/outbound rules for the app SG.
6. **S3 bucket properties** — versioning "Enabled", default encryption on, and
   "Block all public access: On".
7. **GitHub Actions run** — a passing `Terraform` workflow (Validate + Plan) on
   a pull request.

Tip: redact any account IDs / IP addresses you do not want to share publicly.
