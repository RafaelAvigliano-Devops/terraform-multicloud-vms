# GCP Terraform - Provisionamento de VMs

## Visão Geral
Este diretório contém os arquivos Terraform para provisionamento de VMs Windows e Linux no Google Cloud Platform (GCP).

## Estrutura de Arquivos

| Arquivo | Descrição |
|---------|-----------|
| `versions.tf` | Definição de versões dos providers Terraform |
| `providers.tf` | Configuração do provider GCP e autenticação |
| `variables.tf` | Definição de todas as variáveis do projeto |
| `main.tf` | Recursos principais (Compute Engine, VPC, Discos) |
| `outputs.tf` | Outputs expostos para uso externo |

## Pré-Requisitos

1. **Terraform** >= 1.0.0 instalado
2. **gcloud CLI** instalado e configurado
3. **Service Account** do GCP com permissões adequadas

### Configuração de Credenciais

#### Opção 1: Application Default Credentials
```bash
gcloud auth application-default login
```

#### Opção 2: Service Account Key
```bash
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/service-account-key.json"
```

#### Opção 3: gcloud CLI
```bash
gcloud auth login
gcloud config set project PROJECT_ID
```

### Permissões Necessárias
O Service Account deve ter as seguintes roles:
- Compute Admin
- Storage Admin
- Cloud Scheduler Admin
- Security Reviewer

## Como Usar

### 1. Inicializar o Terraform
```bash
cd gcp
terraform init
```

### 2. Criar arquivo de variáveis
Crie um arquivo `terraform.tfvars`:

```hcl
# terraform.tfvars
project_id            = "meu-projeto-gcp"
environment           = "dev"
project_name          = "meuprojeto"
gcp_region            = "us-central1"
gcp_zone              = "us-central1-a"
machine_type          = "e2-medium"
admin_username        = "adminuser"
admin_password        = "SuaSenha123!"
os_type               = "Windows"
vm_count              = 1
data_disk_size_gb    = 50
data_disk_type       = "pd-standard"
enable_backup         = true
backup_retention_days = 7
enable_auto_shutdown  = true
shutdown_time         = "19:00"
startup_time          = "07:00"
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
| `project_id` | string | - | ID do projeto GCP |
| `gcp_region` | string | "us-central1" | Região |
| `gcp_zone` | string | "us-central1-a" | Zona |
| `environment` | string | "dev" | Ambiente: dev ou prod |
| `machine_type` | string | "e2-medium" | Tipo da máquina |
| `os_type` | string | "Windows" | Windows ou Linux |
| `vm_count` | number | 1 | Quantidade de VMs |
| `network_cidr` | string | "10.0.0.0/16" | CIDR da VPC |
| `data_disk_size_gb` | number | 50 | Tamanho do disco |
| `enable_backup` | bool | true | Habilitar backup |
| `backup_retention_days` | number | 7 | Dias de retenção |
| `enable_auto_shutdown` | bool | false | Desligamento automático |

## Recursos Criados

### Rede
- VPC Network com subnets
- Firewall Rules (RDP/SSH)
- Static External IPs

### Compute Engine
- Instance Templates (Windows/Linux)
- Managed Instance Groups
- Persistent Disks para dados

### Backup
- Cloud Storage Bucket
- Versioning habilitado
- Lifecycle com retenção de 7 dias

### Auto-Shutdown
- Cloud Scheduler Jobs
- Agendamento de stop/start
- Integração com Compute Engine API

## Boas Práticas

1. **State remoto**: Use Google Cloud Storage para state
2. **Criptografia**: Use Customer-Managed Keys (CMK)
3. **Service Accounts**: Use least privilege
4. **VPC**: Use Shared VPC para produção
5. **Firewall**: Restrinja regras por IP origem

## Exemplo de Backend Remoto

Adicione ao arquivo `versions.tf`:

```hcl
terraform {
  backend "gcs" {
    bucket = "terraform-state-bucket"
    prefix = "gcp/terraform.tfstate"
  }
}
```

## Suporte

Para dúvidas ou problemas, abra uma issue no repositório.