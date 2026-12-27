variable "vpc_id" {
  description = "Parent VPC identifier"
  type        = string
}

variable "internet_gateway_id" {
  description = "Internet gateway identifier"
  type        = string
}

variable "cidr_block" {
  description = "Dashboard subnet CIDR block"
  type        = string
  default     = "10.70.1.0/24"
}
