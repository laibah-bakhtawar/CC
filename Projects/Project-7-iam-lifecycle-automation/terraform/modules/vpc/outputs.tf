output "vpc_id" {
  description = "Dashboard VPC identifier"
  value       = aws_vpc.this.id
}

output "internet_gateway_id" {
  description = "Internet gateway identifier"
  value       = aws_internet_gateway.this.id
}
