output "username" {
  value = aws_iam_user.this.name
}

output "group_name" {
  value = one(aws_iam_user_group_membership.this.groups)
}
