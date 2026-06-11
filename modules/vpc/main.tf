###############################################################################
# VPC Module
#
# Creates a VPC with public and private subnets spread across the requested
# number of Availability Zones, an Internet Gateway for public egress, and one
# or more NAT Gateways so that private subnets can reach the internet.
###############################################################################

# Look up the AZs available in the active region so subnets are spread
# deterministically across the first `az_count` zones.
data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  # Slice the discovered AZ list down to the requested count.
  azs = slice(data.aws_availability_zones.available.names, 0, var.az_count)

  # Derive subnet CIDRs from the VPC CIDR. Public subnets occupy the first
  # `az_count` /newbits blocks, private subnets the following ones. Using
  # cidrsubnet keeps the addressing deterministic without hardcoding values.
  public_subnet_cidrs = [
    for i in range(var.az_count) : cidrsubnet(var.cidr, var.subnet_newbits, i)
  ]
  private_subnet_cidrs = [
    for i in range(var.az_count) : cidrsubnet(var.cidr, var.subnet_newbits, i + var.az_count)
  ]

  # If single_nat_gateway is true we provision exactly one NAT gateway and
  # route every private subnet through it (cheaper, lower availability).
  # Otherwise we provision one NAT gateway per AZ (HA, higher cost).
  nat_gateway_count = var.enable_nat_gateway ? (var.single_nat_gateway ? 1 : var.az_count) : 0
}

###############################################################################
# Core VPC
###############################################################################
resource "aws_vpc" "this" {
  cidr_block           = var.cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, {
    Name = var.name
  })
}

###############################################################################
# Internet Gateway (public egress)
###############################################################################
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name}-igw"
  })
}

###############################################################################
# Public subnets
###############################################################################
resource "aws_subnet" "public" {
  count = var.az_count

  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.public_subnet_cidrs[count.index]
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name = "${var.name}-public-${local.azs[count.index]}"
    Tier = "public"
  })
}

###############################################################################
# Private subnets
###############################################################################
resource "aws_subnet" "private" {
  count = var.az_count

  vpc_id            = aws_vpc.this.id
  cidr_block        = local.private_subnet_cidrs[count.index]
  availability_zone = local.azs[count.index]

  tags = merge(var.tags, {
    Name = "${var.name}-private-${local.azs[count.index]}"
    Tier = "private"
  })
}

###############################################################################
# NAT Gateways + Elastic IPs (private egress)
###############################################################################
resource "aws_eip" "nat" {
  count = local.nat_gateway_count

  domain = "vpc"

  tags = merge(var.tags, {
    Name = "${var.name}-nat-eip-${count.index}"
  })

  depends_on = [aws_internet_gateway.this]
}

resource "aws_nat_gateway" "this" {
  count = local.nat_gateway_count

  allocation_id = aws_eip.nat[count.index].id
  # NAT gateways live in public subnets so they can reach the IGW.
  subnet_id = aws_subnet.public[count.index].id

  tags = merge(var.tags, {
    Name = "${var.name}-nat-${count.index}"
  })

  depends_on = [aws_internet_gateway.this]
}

###############################################################################
# Public route table (one shared table -> IGW)
###############################################################################
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name}-public-rt"
  })
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  count = var.az_count

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

###############################################################################
# Private route tables (one per AZ -> matching NAT gateway)
###############################################################################
resource "aws_route_table" "private" {
  count = var.az_count

  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name}-private-rt-${local.azs[count.index]}"
  })
}

resource "aws_route" "private_nat" {
  # Only create the default route when a NAT gateway exists.
  count = var.enable_nat_gateway ? var.az_count : 0

  route_table_id         = aws_route_table.private[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  # When single_nat_gateway is true, every private RT points at NAT #0.
  nat_gateway_id = element(aws_nat_gateway.this[*].id, var.single_nat_gateway ? 0 : count.index)
}

resource "aws_route_table_association" "private" {
  count = var.az_count

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}
