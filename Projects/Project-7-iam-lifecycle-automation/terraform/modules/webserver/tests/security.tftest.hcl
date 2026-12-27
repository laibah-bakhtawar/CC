mock_provider "aws" {}

variables {
  vpc_id    = "vpc-0123456789abcdef0"
  subnet_id = "subnet-0123456789abcdef0"
  ami_id    = "ami-0123456789abcdef0"
  key_name  = "p7-mock-key"
  ssh_cidr  = "192.0.2.10/32"
}

run "secure_ec2_configuration" {
  command = plan

  assert {
    condition = (
      aws_instance.dashboard.metadata_options[0].http_tokens == "required" &&
      aws_instance.dashboard.root_block_device[0].encrypted &&
      aws_instance.dashboard.root_block_device[0].delete_on_termination
    )

    error_message = "EC2 security settings are incorrect."
  }

  assert {
    condition = (
      aws_vpc_security_group_ingress_rule.ssh.from_port == 22 &&
      aws_vpc_security_group_ingress_rule.ssh.to_port == 22 &&
      aws_vpc_security_group_ingress_rule.ssh.cidr_ipv4 == var.ssh_cidr
    )

    error_message = "SSH restrictions are incorrect."
  }

  assert {
    condition = (
      length(aws_vpc_security_group_egress_rule.web) == 2 &&
      aws_vpc_security_group_egress_rule.web["80"].to_port == 80 &&
      aws_vpc_security_group_egress_rule.web["443"].to_port == 443
    )

    error_message = "Outbound web rules are incorrect."
  }
}

run "reject_public_ssh" {
  command = plan

  variables {
    ssh_cidr = "0.0.0.0/0"
  }

  expect_failures = [var.ssh_cidr]
}

run "reject_broad_ssh_range" {
  command = plan

  variables {
    ssh_cidr = "192.0.2.0/24"
  }

  expect_failures = [var.ssh_cidr]
}
