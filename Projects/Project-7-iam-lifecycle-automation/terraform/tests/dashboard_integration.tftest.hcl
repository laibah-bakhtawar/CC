mock_provider "aws" {
  mock_resource "aws_instance" {
    override_during = plan

    defaults = {
      public_ip = "192.0.2.20"
    }
  }
}

run "dashboard_off_by_default" {
  command = plan

  assert {
    condition = (
      length(module.dashboard_vpc) == 0 &&
      length(module.dashboard_subnet) == 0 &&
      length(aws_key_pair.dashboard) == 0 &&
      length(module.dashboard_server) == 0
    )

    error_message = "Dashboard must be off by default."
  }
}

run "dashboard_enabled" {
  command = plan

  variables {
    dashboard = {
      ami_id         = "ami-0123456789abcdef0"
      ssh_cidr       = "192.0.2.10/32"
      ssh_public_key = "ssh-ed25519 mock-only"
    }
  }

  assert {
    condition = (
      length(module.dashboard_vpc) == 1 &&
      length(module.dashboard_subnet) == 1 &&
      length(aws_key_pair.dashboard) == 1 &&
      length(module.dashboard_server) == 1 &&
      output.dashboard_public_ip == "192.0.2.20"
    )

    error_message = "Dashboard integration failed."
  }
}
