module "vpc" {
  source = "./modules/vpc"

  vpc_tags = {
    Iac         = true
    Environment = var.environment
  }
}

module "secrets" {
  source = "./modules/secrets"

  secret_name = var.secret_name
}

module "ec2" {
  source = "./modules/ec2"

  vpc_id            = module.vpc.vpc_id
  subnet_id         = module.vpc.subnet_private_id
  instance_type     = var.instance_type
  ssh_allowed_cidrs = var.ssh_allowed_cidrs
  app_secret        = module.secrets.secret_value

  ec2_tags = {
    Iac         = true
    Environment = var.environment
  }
}

module "alb" {
  source = "./modules/alb"

  vpc_id            = module.vpc.vpc_id
  subnet_public_ids = module.vpc.subnet_public_ids
  ec2_instance_id   = module.ec2.instance_id
  ec2_sg_id         = module.ec2.security_group_id

  alb_tags = {
    Iac         = true
    Environment = var.environment
  }
}

output "alb_dns_name" {
  value       = module.alb.alb_dns_name
  description = "DNS do Load Balancer para testar"
}
