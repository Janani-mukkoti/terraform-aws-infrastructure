output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs."
  value       = module.vpc.private_subnet_ids
}

output "app_security_group_id" {
  description = "ID of the application security group."
  value       = module.app_sg.security_group_id
}

output "app_instance_ids" {
  description = "EC2 instance IDs."
  value       = module.app_ec2.instance_ids
}

output "app_instance_private_ips" {
  description = "Private IPs of the EC2 instance(s)."
  value       = module.app_ec2.private_ips
}

output "app_bucket_name" {
  description = "Name of the application S3 bucket."
  value       = module.app_bucket.bucket_name
}

output "app_bucket_arn" {
  description = "ARN of the application S3 bucket."
  value       = module.app_bucket.bucket_arn
}
