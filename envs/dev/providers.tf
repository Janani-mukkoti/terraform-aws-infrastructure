# AWS provider for the dev environment.
#
# The region is driven by a variable (default us-east-1). Credentials are NOT
# configured here on purpose — supply them via environment variables, a shared
# credentials file, an AWS SSO profile, or GitHub Actions OIDC in CI.
provider "aws" {
  region = var.region

  # Apply the common project/environment tags to every resource that supports
  # tagging, so individual modules don't have to re-specify them.
  default_tags {
    tags = local.common_tags
  }
}
