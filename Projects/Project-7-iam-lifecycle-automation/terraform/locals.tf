locals {
  # Add only instructor-approved AWS managed policy ARNs.
  group_policies = {
    CloudAdmins = []
    Developers  = []
    Auditors    = []
  }
}
