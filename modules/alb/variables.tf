variable "alb_tags" {
  type        = map(string)
  default     = {}
  description = "Tags for alb"
}

variable "vpc_id" {
  type        = string
  description = "ID da VPC"
}

variable "subnet_public_ids" {
  type        = list(string)
  description = "IDs das subnets publicas onde o ALB sera criado"
}

variable "ec2_instance_id" {
  type        = string
  description = "ID da instancia EC2 para registrar no target group"
}

variable "ec2_sg_id" {
  type        = string
  description = "ID do security group do EC2 para liberar acesso do ALB"
}
