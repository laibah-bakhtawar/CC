mock_provider "aws" {}

run "vpc_settings" {
  command = plan

  module {
    source = "./modules/vpc"
  }

  assert {
    condition = (
      aws_vpc.this.cidr_block == "10.70.0.0/16" &&
      aws_vpc.this.enable_dns_support &&
      aws_vpc.this.enable_dns_hostnames
    )

    error_message = "Unexpected VPC settings."
  }
}

run "subnet_settings" {
  command = plan

  module {
    source = "./modules/subnet"
  }

  variables {
    vpc_id              = "vpc-0123456789abcdef0"
    internet_gateway_id = "igw-0123456789abcdef0"
  }

  assert {
    condition = (
      aws_subnet.this.cidr_block == "10.70.1.0/24" &&
      !aws_subnet.this.map_public_ip_on_launch &&
      aws_route.internet.destination_cidr_block == "0.0.0.0/0" &&
      aws_route.internet.gateway_id == var.internet_gateway_id
    )

    error_message = "Unexpected subnet or route settings."
  }
}
