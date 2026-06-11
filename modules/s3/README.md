# S3 Module

Creates an S3 bucket with secure-by-default settings: versioning enabled,
server-side encryption, a full public-access block, and an optional lifecycle
rule for cleaning up old object versions and incomplete multipart uploads.

## Secure defaults
- **Versioning** enabled.
- **Encryption** SSE-S3 (AES256) by default, or SSE-KMS when `kms_key_arn` is set.
- **Public access block** with all four protections enabled (fully private).
- **Lifecycle** expires noncurrent versions after 90 days and aborts incomplete
  multipart uploads after 7 days (configurable).

## Usage
```hcl
module "artifacts" {
  source = "../../modules/s3"

  bucket_name        = "myapp-dev-artifacts-123456789012"
  versioning_enabled = true
  lifecycle_enabled  = true

  tags = {
    Project     = "myapp"
    Environment = "dev"
  }
}
```

## Inputs
| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `bucket_name` | Globally unique bucket name. | `string` | n/a | yes |
| `versioning_enabled` | Enable object versioning. | `bool` | `true` | no |
| `kms_key_arn` | KMS key ARN for SSE-KMS (null = SSE-S3). | `string` | `null` | no |
| `force_destroy` | Allow deleting a non-empty bucket. | `bool` | `false` | no |
| `lifecycle_enabled` | Create the lifecycle rule. | `bool` | `true` | no |
| `noncurrent_version_expiration_days` | Days to expire noncurrent versions. | `number` | `90` | no |
| `abort_incomplete_multipart_days` | Days to abort incomplete uploads. | `number` | `7` | no |
| `tags` | Common tags. | `map(string)` | `{}` | no |

## Outputs
| Name | Description |
|------|-------------|
| `bucket_name` | Name of the bucket. |
| `bucket_arn` | ARN of the bucket. |
| `bucket_domain_name` | Domain name of the bucket. |
| `bucket_regional_domain_name` | Regional domain name of the bucket. |

## Note on bucket names
S3 bucket names are globally unique. Appending the AWS account ID (or another
unique suffix) avoids collisions — see the `envs/dev` example which uses the
`aws_caller_identity` data source for this.
