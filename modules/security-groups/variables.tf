variable "name" {
  description = "Name of the security group."
  type        = string
}

variable "description" {
  description = "Human-readable description of the security group's purpose."
  type        = string
  default     = "Managed by Terraform"
}

variable "vpc_id" {
  description = "ID of the VPC in which to create the security group."
  type        = string
}

# Each ingress/egress rule is an object. Optional attributes default to null so
# callers only need to specify the source type they actually use (CIDR, IPv6,
# or another security group). Use ip_protocol = "-1" to mean "all protocols".
variable "ingress_rules" {
  description = "List of ingress rules to attach to the security group."
  type = list(object({
    description                  = optional(string, "Managed by Terraform")
    ip_protocol                  = string
    from_port                    = optional(number)
    to_port                      = optional(number)
    cidr_ipv4                    = optional(string)
    cidr_ipv6                    = optional(string)
    referenced_security_group_id = optional(string)
  }))
  default = []
}

variable "egress_rules" {
  description = "List of egress rules. When empty, an allow-all-outbound rule is created by default."
  type = list(object({
    description                  = optional(string, "Managed by Terraform")
    ip_protocol                  = string
    from_port                    = optional(number)
    to_port                      = optional(number)
    cidr_ipv4                    = optional(string)
    cidr_ipv6                    = optional(string)
    referenced_security_group_id = optional(string)
  }))
  default = []
}

variable "tags" {
  description = "Common tags applied to the security group and its rules."
  type        = map(string)
  default     = {}
}
