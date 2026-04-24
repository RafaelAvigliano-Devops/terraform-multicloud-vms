# AWS Terraform - Provisionamento de VMs

## Visão Geral
Este diretório contém os arquivos Terraform para provisionamento de VMs Windows e Linux na Amazon Web Services (AWS).

## Estrutura de Arquivos

| Arquivo | Descrição |
|---------|-----------|
| `versions.tf` | Definição de versões dos providers Terraform |
| `providers.tf` | Configuração do provider AWS e autenticação |
| `variables.tf` | Definição de todas as variáveis do projeto |
| `main.tf` | Recursos principais (EC2, VPC, EBS, Backup) |
| `outputs.tf` | Outputs expostos para uso externo |

## Pré-Requisitos

1. **Terraform** >= 1.0.0 instalado
2. **AWS CLI** instalado e configurado
3. **Credenciais AWS** configuradas

### Configuração de Credenciais

#### Opção 1: AWS CLI
```bash
aws configure
```

#### Opção 2: Variáveis de Ambiente
```bash
export AWS_ACCESS_KEY_ID="AKIAIOSFODNN7EXAMPLE"
export AWS_SECRET_ACCESS_KEY="wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
export AWS_DEFAULT_REGION="us-east-1"
```

#### Opção 3: IAM Role
Em instâncias EC2, use IAM Roles para autenticação automática.

## Como Usar

### 1. Inicializar o Terraform
```bash
cd aws
terraform init
```

### 2. Criar arquivo de variáveis (opcional)
Crie um arquivo `terraform.tfvars`:

```hcl
# terraform.tfvars
environment          = "dev"
project_name         = "meuprojeto"
aws_region           = "us-east-1"
instance_type        = "t3.small"
admin_username       = "adminuser"
admin_password       = "SuaSenha123!"
os_type              = "Windows"
vm_count             = 1
data_disk_size_gb    = 50
data_disk_type       = "gp2"
enable_backup        = true
backup_retention_days = 7
enable_auto_shutdown = true
shutdown_time        = "19:00"
startup_time         = "07:00"
```

### 3. Validar e planejar
```bash
terraform validate
terraform plan -out=tfplan
```

### 4. Aplicar
```bash
terraform apply tfplan
```

### 5. Destruir
```bash
terraform destroy
```

## Variáveis Principais

| Variável | Tipo | Padrão | Descrição |
|----------|------|--------|-----------|
| `aws_region` | string | "us-east-1" | Região AWS |
| `environment` | string | "dev" | Ambiente: dev ou prod |
| `instance_type` | string | "t3.small" | Tipo da instância |
| `os_type` | string | "Windows" | Windows ou Linux |
| `vm_count` | number | 1 | Quantidade de VMs |
| `vpc_cidr` | string | "10.0.0.0/16" | CIDR da VPC |
| `data_disk_size_gb` | number | 50 | Tamanho do disco |
| `enable_backup` | bool | true | Habilitar backup |
| `backup_retention_days` | number | 7 | Dias de retenção |
| `enable_auto_shutdown` | bool | false | Desligamento automático |

## Recursos Criados

### Rede
- VPC com CIDR configurável
- Subnets pública e privada
- Internet Gateway
- Route Tables
- Security Groups (RDP/SSH/HTTP/HTTPS)

### Instâncias EC2
- Windows (Windows Server 2022)
- Linux (Ubuntu 22.04 LTS)
- Elastic IPs
- EBS Volumes para dados

### Backup
- AWS Backup Plan
- AWS Backup Vault
- Retenção de 7 dias
- Seleção por tag

### Desligamento Automático
- AWS Instance Scheduler
- CloudWatch Scheduled Actions
- Agendamento via cron

## Boas Práticas

1. **State remoto**: Use S3 para armazenar o state
2. **Criptografia**: Habilite encryption em EBS
3. **Tags**: Use tags para organização e custo
4. **IAM**: Use roles em vez de credenciais fixas
5. **VPC**: Use subnets privadas para produção

## Exemplo de Backend Remoto

Adicione ao arquivo `versions.tf`:

```hcl
terraform {
  backend "s3" {
    bucket = "terraform-state-bucket"
    key    = "aws/terraform.tfstate"
    region = "us-east-1"
  }
}
```

## Suporte

Para dúvidas ou problemas, abra uma issue no repositório.