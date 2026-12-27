output "subnet_id" {
  description = "Dashboard subnet identifier"
  value       = aws_subnet.this.id

  depends_on = [
    aws_route.internet,
    aws_route_table_association.this
  ]
}
