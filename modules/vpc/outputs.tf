output "vpc_id" {
  value       = data.aws_vpc.vpc.id
  sensitive   = false
  description = "ID VPC"
}

output "subnet_public_ids" {
  value       = [data.aws_subnet.subnet-public-a.id, data.aws_subnet.subnet-public-b.id]
  sensitive   = false
  description = "IDs das subnets publicas"
}

output "subnet_private_id" {
  value       = data.aws_subnet.subnet-private.id
  sensitive   = false
  description = "ID subnet privada"
}
