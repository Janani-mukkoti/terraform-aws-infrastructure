###############################################################################
# S3 Module
#
# Creates an S3 bucket with secure defaults: versioning, server-side
# encryption, a full public-access block, and an optional lifecycle rule to
# expire / transition noncurrent object versions.
###############################################################################

resource "aws_s3_bucket" "this" {
  bucket        = var.bucket_name
  force_destroy = var.force_destroy

  tags = merge(var.tags, {
    Name = var.bucket_name
  })
}

###############################################################################
# Versioning
###############################################################################
resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = var.versioning_enabled ? "Enabled" : "Suspended"
  }
}

###############################################################################
# Server-side encryption (SSE-S3 by default, or SSE-KMS when a key is given)
###############################################################################
resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = var.kms_key_arn != null ? "aws:kms" : "AES256"
      kms_master_key_id = var.kms_key_arn
    }
    # Reduce KMS request costs by reusing the bucket key for objects.
    bucket_key_enabled = var.kms_key_arn != null
  }
}

###############################################################################
# Public access block (all four protections enabled = bucket is fully private)
###############################################################################
resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = true
  block_public_policy      = true
  ignore_public_acls       = true
  restrict_public_buckets = true
}

###############################################################################
# Optional lifecycle configuration for noncurrent (versioned) objects
###############################################################################
resource "aws_s3_bucket_lifecycle_configuration" "this" {
  count = var.lifecycle_enabled ? 1 : 0

  bucket = aws_s3_bucket.this.id

  # Ensure versioning is configured before lifecycle rules are applied.
  depends_on = [aws_s3_bucket_versioning.this]

  rule {
    id     = "expire-noncurrent-versions"
    status = "Enabled"

    filter {} # Applies to all objects in the bucket.

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_expiration_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = var.abort_incomplete_multipart_days
    }
  }
}
