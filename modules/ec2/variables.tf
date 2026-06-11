variable "name" {
  description = "Name prefix for the instance(s)."
  type        = string
}

variable "instance_count" {
  description = "Number of identical instances to launch."
  type        = number
  default     = 1
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "subnet_id" {
  description = "ID of the subnet to launch the instance(s) into."
  type        = string
}

variable "security_group_ids" {
  description = "List of security group IDs to attach to the instance(s)."
  type        = list(string)
}

variable "ami_id" {
  description = "Specific AMI ID to use. When null, the latest Amazon Linux 2023 AMI is resolved from SSM."
  type        = string
  default     = null
}

variable "ssm_ami_parameter" {
  description = "SSM parameter name used to resolve the default AMI."
  type        = string
  default     = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

variable "iam_instance_profile" {
  description = "Optional IAM instance profile name to attach (e.g. for SSM access)."
  type        = string
  default     = null
}

variable "associate_public_ip_address" {
  description = "Whether to assign a public IP. Keep false for private-subnet instances."
  type        = bool
  default     = false
}

variable "key_name" {
  description = "Optional EC2 key pair name for SSH access."
  type        = string
  default     = null
}

variable "user_data" {
  description = "Optional user data script to run on first boot."
  type        = string
  default     = null
}

variable "root_volume_size" {
  description = "Size of the root EBS volume in GiB."
  type        = number
  default     = 20
}

variable "root_volume_type" {
  description = "Type of the root EBS volume."
  type        = string
  default     = "gp3"
}

variable "enable_detailed_monitoring" {
  description = "Whether to enable detailed (1-minute) CloudWatch monitoring."
  type        = bool
  default     = false
}

variable "enable_termination_protection" {
  description = "Whether to enable EC2 termination protection."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags applied to the instance(s)."
  type        = map(string)
  default     = {}
}
