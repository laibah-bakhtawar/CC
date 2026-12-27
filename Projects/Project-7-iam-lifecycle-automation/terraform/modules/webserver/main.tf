# Dedicated dashboard security group
resource "aws_security_group" "dashboard" {
  name_prefix = "p7-audit-sg-"
  description = "Restricted access for IAM audit dashboard"
  vpc_id      = var.vpc_id

  tags = {
    Name = "p7-audit-sg"
  }
}

# Restricted SSH access
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.dashboard.id

  description = "SSH from authorized administrator"
  cidr_ipv4   = var.ssh_cidr
  ip_protocol = "tcp"
  from_port   = 22
  to_port     = 22
}

# Outbound HTTP and HTTPS for package installation
resource "aws_vpc_security_group_egress_rule" "web" {
  for_each = toset(["80", "443"])

  security_group_id = aws_security_group.dashboard.id

  description = "Outbound package repository access"
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port   = tonumber(each.value)
  to_port     = tonumber(each.value)
}

# EC2 audit dashboard server
resource "aws_instance" "dashboard" {
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = var.subnet_id
  key_name      = var.key_name

  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.dashboard.id
  ]

  # Require IMDSv2
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  # Encrypted root storage
  root_block_device {
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name    = "p7-audit-server"
    Purpose = "IAM-Audit-Dashboard"
  }

  depends_on = [
    aws_vpc_security_group_ingress_rule.ssh,
    aws_vpc_security_group_egress_rule.web
  ]
}
