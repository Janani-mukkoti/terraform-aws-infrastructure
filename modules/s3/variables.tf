variable "bucket_name" {
  description = "Globally unique name of the S3 bucket."
  type        = string
}

variable "versioning_enabled" {
  description = "Whether to enable object versioning."
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "Optional KMS key ARN for SSE-KMS encryption. When null, SSE-S3 (AES256) is used."
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Allow Terraform to delete a non-empty bucket on destroy. Keep false for production data."
  type        = bool
  default     = false
}

variable "lifecycle_enabled" {
  description = "Whether to create the lifecycle rule for noncurrent versions and incomplete uploads."
  type        = bool
  default     = true
}

variable "noncurrent_version_expiration_days" {
  description = "Number of days after which noncurrent object versions are expired."
  type        = number
  default     = 90
}

variable "abort_incomplete_multipart_days" {
  description = "Number of days after which incomplete multipart uploads are aborted."
  type        = number
  default     = 7
}

variable "tags" {
  description = "Common tags applied to the bucket."
  type        = map(string)
  default     = {}
}
