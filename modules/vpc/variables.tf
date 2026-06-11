variable "name" {
  description = "Name prefix applied to the VPC and all of its child resources."
  type        = string
}

variable "cidr" {
  description = "CIDR block for the VPC (e.g. 10.0.0.0/16)."
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of Availability Zones to spread subnets across."
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 1 && var.az_count <= 4
    error_message = "az_count must be between 1 and 4."
  }
}

variable "subnet_newbits" {
  description = "Additional bits to add to the VPC CIDR prefix when carving subnets (e.g. 8 turns a /16 into /24 subnets)."
  type        = number
  default     = 8
}

variable "enable_nat_gateway" {
  description = "Whether to create NAT gateway(s) so private subnets can egress to the internet."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "When true, provision a single shared NAT gateway instead of one per AZ (cheaper, less highly available)."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
