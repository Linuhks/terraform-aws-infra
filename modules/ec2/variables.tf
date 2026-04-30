variable "ec2_tags" {
  type        = map(string)
  default     = {}
  description = "Tags for ec2"
}

variable "subnet_id" {
  type        = string
  description = "ID da subnet onde o EC2 sera criado"
}

variable "vpc_id" {
  type        = string
  description = "ID da VPC"
}

variable "instance_type" {
  type        = string
  default     = "t3.micro"
  description = "Tipo da instancia EC2"
}

variable "ssh_allowed_cidrs" {
  type        = list(string)
  default     = []
  description = "CIDRs com acesso SSH ao EC2. Lista vazia desativa o SSH."
}

variable "app_secret" {
  type        = string
  sensitive   = true
  description = "Secret da aplicacao vindo do Secrets Manager"
}
