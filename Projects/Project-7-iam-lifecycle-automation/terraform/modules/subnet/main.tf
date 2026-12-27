# Dashboard subnet
resource "aws_subnet" "this" {
  vpc_id                  = var.vpc_id
  cidr_block              = var.cidr_block
  map_public_ip_on_launch = false

  tags = {
    Name = "p7-audit-subnet"
  }
}

# Dedicated route table
resource "aws_route_table" "this" {
  vpc_id = var.vpc_id

  tags = {
    Name = "p7-audit-rt"
  }
}

# Internet route
resource "aws_route" "internet" {
  route_table_id         = aws_route_table.this.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = var.internet_gateway_id
}

# Associate subnet with route table
resource "aws_route_table_association" "this" {
  subnet_id      = aws_subnet.this.id
  route_table_id = aws_route_table.this.id
}
