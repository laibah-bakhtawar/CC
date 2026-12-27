# Optional dashboard configuration
variable "dashboard" {
  description = "Optional EC2 dashboard settings"

  type = object({
    ami_id         = string
    ssh_cidr       = string
    ssh_public_key = string
  })

  default = null
}

# Enable infrastructure only when required
locals {
  dashboard_count = var.dashboard == null ? 0 : 1
}

# VPC module
module "dashboard_vpc" {
  source = "./modules/vpc"
  count  = local.dashboard_count
}

# Subnet module
module "dashboard_subnet" {
  source = "./modules/subnet"
  count  = local.dashboard_count

  vpc_id = module.dashboard_vpc[count.index].vpc_id

  internet_gateway_id = module.dashboard_vpc[count.index].internet_gateway_id
}

# Register SSH public key
resource "aws_key_pair" "dashboard" {
  count = local.dashboard_count

  key_name_prefix = "p7-audit-"
  public_key      = trimspace(var.dashboard.ssh_public_key)
}

# EC2 dashboard server
module "dashboard_server" {
  source = "./modules/webserver"
  count  = local.dashboard_count

  vpc_id    = module.dashboard_vpc[count.index].vpc_id
  subnet_id = module.dashboard_subnet[count.index].subnet_id
  ami_id    = var.dashboard.ami_id
  ssh_cidr  = var.dashboard.ssh_cidr
  key_name  = aws_key_pair.dashboard[count.index].key_name
}

# Restricted output
output "dashboard_public_ip" {
  value     = one(module.dashboard_server[*].public_ip)
  sensitive = true
}
