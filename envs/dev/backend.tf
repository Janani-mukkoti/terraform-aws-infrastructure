# Remote state backend (commented out by default).
#
# For a single-developer / first-run experience Terraform uses local state. For
# team use, enable the S3 backend below for shared, locked, versioned state.
#
# Prerequisites (create these ONCE, before `terraform init`):
#   1. An S3 bucket for state (versioning + encryption enabled).
#   2. A DynamoDB table with a primary key named "LockID" (string) for locking.
#
# Then uncomment the block, fill in your values, and run `terraform init`.
#
# terraform {
#   backend "s3" {
#     bucket         = "my-terraform-state-bucket"   # globally-unique bucket name
#     key            = "terraform-aws-infrastructure/dev/terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "terraform-locks"             # table with LockID (String) key
#     encrypt        = true
#   }
# }
