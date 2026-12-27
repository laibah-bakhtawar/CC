output "instance_id" {
  description = "Dashboard EC2 instance identifier"
  value       = aws_instance.dashboard.id
}

output "public_ip" {
  description = "Dashboard server address for SSH"
  value       = aws_instance.dashboard.public_ip
  sensitive   = true
}

output "security_group_id" {
  description = "Dashboard security group identifier"
  value       = aws_security_group.dashboard.id
}
