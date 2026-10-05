output "id" {
  description = "EC2 instance ID."
  value       = aws_instance.this.id
}
output "private_ip" {
  description = "EC2 private IPv4 address."
  value       = aws_instance.this.private_ip
}
