variable "vpc_id" {
  description = "Dashboard VPC identifier"
  type        = string
}

variable "subnet_id" {
  description = "Dashboard subnet identifier"
  type        = string
}

variable "ami_id" {
  description = "Ubuntu machine image identifier"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "EC2 SSH public key pair name"
  type        = string
}

variable "ssh_cidr" {
  description = "Authorized SSH source IPv4 address"
  type        = string
  nullable    = false

  validation {
    condition = (
      can(cidrnetmask(var.ssh_cidr)) &&
      endswith(var.ssh_cidr, "/32")
    )

    error_message = "SSH access requires a single IPv4 /32 address."
  }
}
