resource "aws_vpc" "multi_node_vpc" {
  cidr_block           = var.cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = merge(local.common_tags, {
    Name = "multi-node-vpc"
  })
}

resource "aws_subnet" "private_subnet" {
  vpc_id     = aws_vpc.multi_node_vpc.id
  cidr_block = var.cidr_block
  tags = merge(local.common_tags, {
    Name = "multi-node-subnet"
  })
}
