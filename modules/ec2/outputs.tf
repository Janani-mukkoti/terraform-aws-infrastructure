output "instance_ids" {
  description = "List of EC2 instance IDs."
  value       = aws_instance.this[*].id
}

output "private_ips" {
  description = "List of private IP addresses assigned to the instance(s)."
  value       = aws_instance.this[*].private_ip
}

output "public_ips" {
  description = "List of public IP addresses (empty when no public IP is assigned)."
  value       = aws_instance.this[*].public_ip
}

output "ami_id" {
  description = "AMI ID the instance(s) were launched from."
  value       = local.ami_id
}
