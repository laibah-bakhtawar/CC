mock_provider "aws" {}

run "active_csv_memberships" {
  command = plan

  assert {
    condition = output.user_groups == {
      for u in local.csv_users : u.username => u.group if u.status == "active"
    }
    error_message = "Planned memberships do not match the active CSV rows."
  }
}
