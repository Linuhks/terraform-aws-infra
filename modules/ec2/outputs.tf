output "instance_id" {
  value       = aws_instance.ec2.id
  sensitive   = false
  description = "ID da instancia EC2"
}

output "private_ip" {
  value       = aws_instance.ec2.private_ip
  sensitive   = false
  description = "IP privado da instancia EC2"
}

output "security_group_id" {
  value       = aws_security_group.ec2.id
  sensitive   = false
  description = "ID do security group do EC2"
}
