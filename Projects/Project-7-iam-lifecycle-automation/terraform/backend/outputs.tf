# Name of the Terraform state bucket
output "state_bucket_name" {
  description = "Name of the private S3 bucket for Terraform state"
  value       = aws_s3_bucket.tf_state.id
}

# ARN of the Terraform state bucket
output "state_bucket_arn" {
  description = "ARN of the Terraform state bucket"
  value       = aws_s3_bucket.tf_state.arn
}

# AWS region of the Terraform state bucket
output "state_bucket_region" {
  description = "AWS region configured for the state bucket"
  value       = var.aws_region
}

# Versioning status
output "bucket_versioning_status" {
  description = "Versioning status of the Terraform state bucket"
  value       = aws_s3_bucket_versioning.tf_state.versioning_configuration[0].status
}