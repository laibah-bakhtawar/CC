locals {
  csv_users = csvdecode(file("${path.module}/../data/users.csv"))
  usernames = [for u in local.csv_users : lower(u.username)]

  active_users = {
    for u in local.csv_users : u.username => u
    if u.status == "active"
  }
}

module "iam_users" {
  source   = "./modules/iam_users"
  for_each = local.active_users

  username   = each.key
  owner      = each.value.owner
  group_name = module.iam_groups[each.value.group].name
}

output "user_groups" {
  value = { for u in module.iam_users : u.username => u.group_name }

  precondition {
    condition     = contains([for u in local.active_users : u.group], "CloudAdmins")
    error_message = "Keep at least one active CloudAdmins member."
  }

  precondition {
    condition     = length(distinct(local.usernames)) == length(local.usernames)
    error_message = "Duplicate username in CSV."
  }

  precondition {
    condition = alltrue([
      for u in local.csv_users : (
        trimspace(u.username) != "" &&
        trimspace(u.owner) != "" &&
        contains(keys(local.group_policies), u.group) &&
        contains(["active", "inactive"], u.status)
      )
    ])
    error_message = "Invalid username, owner, group or status."
  }
}
