# AWS region for the Terraform state bucket
variable "aws_region" {
  description = "AWS region where the Terraform state bucket will be created"
  type        = string
  default     = "ap-southeast-1"
}

# Prefix for the private S3 state bucket
variable "state_bucket_prefix" {
  description = "Name prefix for the private Terraform state bucket"
  type        = string
  default     = "p7-iam-tfstate-"
}

# Project name for resource identification
variable "project_name" {
  description = "Project name used for AWS resource tagging"
  type        = string
  default     = "Project7-IAM-Lifecycle-Automation"
}

# Environment identifier
variable "environment" {
  description = "Deployment environment for the project"
  type        = string
  default     = "development"
}