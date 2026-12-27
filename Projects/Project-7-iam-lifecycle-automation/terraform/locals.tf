locals {
  # Proposed for review. Approval is required before deployment.
  iam_read = "arn:aws:iam::aws:policy/IAMReadOnlyAccess"
  vpc_read = "arn:aws:iam::aws:policy/AmazonVPCReadOnlyAccess"

  group_policies = {
    CloudAdmins = [local.iam_read, local.vpc_read]
    Developers  = [local.vpc_read]
    Auditors    = [local.iam_read]
  }
}
