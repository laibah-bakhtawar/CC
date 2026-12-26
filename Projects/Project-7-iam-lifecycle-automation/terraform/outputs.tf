output "group_names" {
  value = [for g in module.iam_groups : g.name]
}

output "group_policy_arns" {
  value = { for name, g in module.iam_groups : name => g.policy_arns }
}
