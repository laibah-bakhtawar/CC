variable "group_name" {
  type = string
}

variable "policy_arns" {
  type = set(string)

  validation {
    condition = alltrue([
      for arn in var.policy_arns : startswith(arn, "arn:aws:iam::aws:policy/")
    ])
    error_message = "Only AWS managed policy ARNs are allowed."
  }
}
