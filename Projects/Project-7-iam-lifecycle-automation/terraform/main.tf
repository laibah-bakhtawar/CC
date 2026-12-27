module "iam_groups" {
  source   = "./modules/iam_groups"
  for_each = local.group_policies

  group_name  = each.key
  policy_arns = each.value
}
