###############################################################################
# Security Groups Module
#
# Creates a single security group and attaches ingress/egress rules supplied as
# lists of objects. Rules are managed as standalone aws_vpc_security_group_*
# resources (the modern replacement for inline rules) so they can be added or
# removed without forcing the security group itself to be recreated.
###############################################################################

resource "aws_security_group" "this" {
  name        = var.name
  description = var.description
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = var.name
  })

  # Allow the SG to be replaced cleanly when referenced by other resources.
  lifecycle {
    create_before_destroy = true
  }
}

###############################################################################
# Ingress rules
#
# Each rule is keyed by a deterministic string so Terraform tracks it stably in
# state even if the list order changes.
###############################################################################
resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = {
    for idx, rule in var.ingress_rules :
    "${rule.ip_protocol}-${rule.from_port}-${rule.to_port}-${idx}" => rule
  }

  security_group_id = aws_security_group.this.id
  description       = each.value.description
  ip_protocol       = each.value.ip_protocol
  # from_port/to_port are ignored by AWS when ip_protocol is "-1" (all).
  from_port = each.value.ip_protocol == "-1" ? null : each.value.from_port
  to_port   = each.value.ip_protocol == "-1" ? null : each.value.to_port

  # Exactly one source type should be set per rule.
  cidr_ipv4                    = each.value.cidr_ipv4
  cidr_ipv6                    = each.value.cidr_ipv6
  referenced_security_group_id = each.value.referenced_security_group_id

  tags = var.tags
}

###############################################################################
# Egress rules (defaults to allow-all outbound when none supplied)
###############################################################################
locals {
  # Default egress allows all outbound traffic, matching common expectations.
  default_egress_rules = [
    {
      description                  = "Allow all outbound traffic"
      ip_protocol                  = "-1"
      from_port                    = null
      to_port                      = null
      cidr_ipv4                    = "0.0.0.0/0"
      cidr_ipv6                    = null
      referenced_security_group_id = null
    }
  ]

  egress_rules = length(var.egress_rules) > 0 ? var.egress_rules : local.default_egress_rules
}

resource "aws_vpc_security_group_egress_rule" "this" {
  for_each = {
    for idx, rule in local.egress_rules :
    "${rule.ip_protocol}-${coalesce(rule.from_port, 0)}-${coalesce(rule.to_port, 0)}-${idx}" => rule
  }

  security_group_id = aws_security_group.this.id
  description       = each.value.description
  ip_protocol       = each.value.ip_protocol
  from_port         = each.value.ip_protocol == "-1" ? null : each.value.from_port
  to_port           = each.value.ip_protocol == "-1" ? null : each.value.to_port

  cidr_ipv4                    = each.value.cidr_ipv4
  cidr_ipv6                    = each.value.cidr_ipv6
  referenced_security_group_id = each.value.referenced_security_group_id

  tags = var.tags
}
