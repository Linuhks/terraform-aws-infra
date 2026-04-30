variable "environment" {
  type        = string
  description = "Nome do ambiente (dev, staging, prod)"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Ambiente deve ser dev, staging ou prod."
  }
}

variable "instance_type" {
  type        = string
  description = "Tipo da instancia EC2"
}

variable "ssh_allowed_cidrs" {
  type        = list(string)
  default     = []
  description = "CIDRs com acesso SSH ao EC2. Lista vazia desativa o SSH."
}

variable "secret_name" {
  type        = string
  description = "Nome do secret no AWS Secrets Manager"
}
