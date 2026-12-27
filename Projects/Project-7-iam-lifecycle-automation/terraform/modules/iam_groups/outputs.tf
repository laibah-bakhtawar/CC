output "name" {
  value = aws_iam_group.this.name
}

output "policy_arns" {
  value = sort([for a in aws_iam_group_policy_attachment.this : a.policy_arn])
}
