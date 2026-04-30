# Infraestrutura AWS com Terraform

Infraestrutura distribuída em três ambientes (dev, staging e prod) usando módulos Terraform. Inclui VPC, EC2, Application Load Balancer e integração com AWS Secrets Manager.

## Arquitetura

```
Internet
    │
    ▼
Application Load Balancer (subnet pública — us-east-1a e us-east-1b)
    │
    ▼
EC2 + Nginx (subnet privada — us-east-1a)
    │
    ▼
NAT Gateway → Internet (saída somente)
```

O EC2 nunca fica exposto diretamente à internet. Todo tráfego de entrada passa pelo ALB. O EC2 acessa a internet de saída (ex: atualizações) via NAT Gateway.

## Estrutura de arquivos

```
terraform/
├── main.tf              # Raiz — chama todos os módulos
├── variables.tf         # Variáveis globais (environment, instance_type, etc)
├── providers.tf         # Configuração do provider AWS
├── envs/
│   ├── dev.tfvars.example
│   ├── staging.tfvars.example
│   └── prod.tfvars.example
└── modules/
    ├── vpc/             # Rede — VPC, subnets, NAT, IGW, route tables
    ├── ec2/             # Instância — AMI, security group, user_data
    ├── alb/             # Load Balancer — ALB, target group, listener
    └── secrets/         # Leitura de secrets do AWS Secrets Manager
```

## Módulos

### `modules/vpc`
Cria toda a camada de rede:

| Recurso | Descrição |
|---|---|
| `aws_vpc` | VPC principal com CIDR `10.0.0.0/16` |
| `aws_internet_gateway` | Permite tráfego entre a VPC e a internet |
| `aws_subnet.subnet-public-a` | Subnet pública em `us-east-1a` (`10.0.0.0/20`) |
| `aws_subnet.subnet-public-b` | Subnet pública em `us-east-1b` (`10.0.16.0/20`) |
| `aws_subnet.subnet-private` | Subnet privada em `us-east-1a` (`10.0.128.0/20`) |
| `aws_eip` | IP elástico fixo para o NAT Gateway |
| `aws_nat_gateway` | Roteia tráfego de saída da subnet privada |
| `aws_route_table.public` | Rota `0.0.0.0/0` → Internet Gateway |
| `aws_route_table.private` | Rota `0.0.0.0/0` → NAT Gateway |

### `modules/ec2`
Cria a instância e seu firewall:

| Recurso | Descrição |
|---|---|
| `aws_security_group` | Firewall do EC2. SSH configurável por ambiente |
| `aws_instance` | Amazon Linux 2023 com Nginx instalado via `user_data` |

A AMI é buscada automaticamente via data source (`most_recent = true`), sem precisar hardcodar IDs.

### `modules/alb`
Cria o load balancer e conecta ao EC2:

| Recurso | Descrição |
|---|---|
| `aws_security_group` | Firewall do ALB — porta 80 aberta para internet |
| `aws_security_group_rule` | Libera porta 80 do ALB para o EC2 |
| `aws_lb` | Application Load Balancer, internet-facing, em duas AZs |
| `aws_lb_target_group` | Define o EC2 como destino na porta 80 |
| `aws_lb_listener` | Escuta na porta 80 e encaminha ao target group |
| `aws_lb_target_group_attachment` | Registra o EC2 no target group |

### `modules/secrets`
Lê secrets do AWS Secrets Manager via data source. O valor nunca é escrito no código — apenas lido em tempo de execução e injetado no EC2 como variável de ambiente.

## Ambientes

| Variável | dev | staging | prod |
|---|---|---|---|
| `instance_type` | t3.micro | t3.small | t3.large |
| `ssh_allowed_cidrs` | `0.0.0.0/0` | `10.0.0.0/8` | `[]` (desativado) |
| `secret_name` | `dev/app/secret_key` | `staging/app/secret_key` | `prod/app/secret_key` |

## Pré-requisitos

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.0
- AWS CLI configurado com um perfil válido
- Variável de ambiente `AWS_PROFILE` definida com o nome do seu perfil AWS
- Secrets criados no AWS Secrets Manager (ver seção abaixo)

## Configuração inicial

### 1. Criar os secrets na AWS

Os secrets devem ser criados manualmente antes do primeiro `terraform apply`:

```bash
aws secretsmanager create-secret \
  --name "dev/app/secret_key" \
  --secret-string "seu-valor-secreto" \
  --profile joaoroberto

aws secretsmanager create-secret \
  --name "staging/app/secret_key" \
  --secret-string "seu-valor-secreto" \
  --profile joaoroberto

aws secretsmanager create-secret \
  --name "prod/app/secret_key" \
  --secret-string "seu-valor-secreto" \
  --profile joaoroberto
```

### 2. Criar os arquivos de variáveis

Copie os arquivos `.example` e preencha com os valores reais. Esses arquivos **não são versionados** (estão no `.gitignore`):

```bash
cp envs/dev.tfvars.example envs/dev.tfvars
cp envs/staging.tfvars.example envs/staging.tfvars
cp envs/prod.tfvars.example envs/prod.tfvars
```

## Deploy

```bash
# Definir o perfil AWS antes de qualquer comando Terraform
export AWS_PROFILE=seu-perfil

# Inicializar o Terraform (apenas na primeira vez)
terraform init

# Criar o workspace do ambiente (apenas na primeira vez)
terraform workspace new dev
terraform workspace new staging
terraform workspace new prod
```

### Aplicar por ambiente

```bash
# dev
terraform workspace select dev
terraform apply -var-file="envs/dev.tfvars"

# staging
terraform workspace select staging
terraform apply -var-file="envs/staging.tfvars"

# prod
terraform workspace select prod
terraform apply -var-file="envs/prod.tfvars"
```

### Destruir por ambiente

```bash
terraform workspace select dev
terraform destroy -var-file="envs/dev.tfvars"
```

## Testando

Após o `apply`, o DNS do ALB aparece no output:

```bash
terraform output alb_dns_name
```

Aguarde ~2-3 minutos para o health check do ALB validar o EC2 e então acesse:

```bash
curl http://<alb_dns_name>
```

A página padrão do Nginx deve responder.

## Segurança

- O EC2 **não possui IP público** e fica em subnet privada
- Acesso SSH é configurável por ambiente via `ssh_allowed_cidrs` — desativado em prod
- Secrets nunca são escritos no código — lidos do AWS Secrets Manager em tempo de execução
- Os arquivos `.tfvars` e `.tfstate` estão no `.gitignore`
- O security group do EC2 só aceita tráfego na porta 80 vindo do ALB
