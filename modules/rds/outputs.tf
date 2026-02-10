output "endpoint" {
  description = "RDS endpoint"
  value       = aws_db_instance.wordpress_db.endpoint
}

output "address" {
  description = "RDS address"
  value       = aws_db_instance.wordpress_db.address
}