# Azure Terraform - Provisionamento de VMs

## Visão Geral
Este diretório contém os arquivos Terraform para provisionamento de VMs Windows e Linux no Microsoft Azure.

## Estrutura de Arquivos

| Arquivo | Descrição |
|---------|-----------|
| `versions.tf` | Definição de versões dos providers Terraform |
| `providers.tf` | Configuração do provider Azure e autenticação |
| `variables.tf` | Definição de todas as variáveis do projeto |
| `main.tf` | Recursos principais (VMs, rede, discos, backup) |
| `outputs.tf` | Outputs expostos para uso externo |

## Pré-Requisitos

1. **Terraform** >= 1.0.0 instalado
2. **Azure CLI** instalado e configurado
3. **Credenciais do Azure** configuradas

### Configuração de Credenciais

#### Opção 1: Variáveis de Ambiente
```bash
export ARM_SUBSCRIPTION_ID="seu-subscription-id"
export ARM_TENANT_ID="seu-tenant-id"
export ARM_CLIENT_ID="seu-client-id"
export ARM_CLIENT_SECRET="seu-client-secret"
```

#### Opção 2: Azure CLI
```bash
az login
az account set --subscription "nome-da-subscription"
```

#### Opção 3: Service Principal
Crie um Service Principal com contributor role:
```bash
az ad sp create-for-rbac --role="Contributor" --scopes="/subscriptions/<subscription-id>"
```

## Como Usar

### 1. Inicializar o Terraform
```bash
cd azure
terraform init
```

### 2. Criar arquivo de variáveis (opcional)
Crie um arquivo `terraform.tfvars` com suas configurações:

```hcl
# terraform.tfvars
environment         = "dev"
project_name        = "meuprojeto"
location            = "brazilsouth"
vm_size             = "Standard_B2s"
admin_username      = "adminuser"
admin_password      = "SuaSenha123!"
os_type             = "Windows"
vm_count            = 1
data_disk_size_gb   = 50
enable_backup       = true
backup_retention_days = 7
enable_auto_shutdown = true
shutdown_time       = "19:00"
startup_time        = "07:00"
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

### 5. Destruir (quando necessário)
```bash
terraform destroy
```

## Variáveis Principais

| Variável | Tipo | Padrão | Descrição |
|----------|------|--------|-----------|
| `environment` | string | "dev" | Ambiente: dev ou prod |
| `location` | string | "brazilsouth" | Região do Azure |
| `vm_size` | string | "Standard_B2s" | Tamanho da VM |
| `os_type` | string | "Windows" | Windows ou Linux |
| `vm_count` | number | 1 | Quantidade de VMs |
| `data_disk_size_gb` | number | 50 | Tamanho do disco |
| `enable_backup` | bool | true | Habilitar backup |
| `backup_retention_days` | number | 7 | Dias de retenção |
| `enable_auto_shutdown` | bool | false | Desligamento automático |

## Recursos Criados

### Rede
- Virtual Network com CIDR configurável
- Subnet para as VMs
- Network Security Group com regras para RDP/SSH
- Public IPs para acesso externo

### VMs
- Windows VMs (Windows Server 2022)
- Linux VMs (Ubuntu 22.04 LTS)
- Managed Disks para dados

### Backup
- Recovery Services Vault
- Política de backup diário
- Retenção de 7 dias
- Proteção automática das VMs

### Desligamento Automático
- Agendamento de shutdown diário
- Notificações por email
- Configuração de timezone

## Boas Práticas

1. **State remoto**: Use Azure Blob Storage para armazenar o state
2. **Variáveis sensíveis**: Use `sensitive = true` para senhas
3. **Tags**: Sempre use tags para organização
4. **Módulos**: Considere modularizar para reuso
5. **Backend**: Configure remote backend em produção

## Exemplo de Backend Remoto

Adicione ao arquivo `versions.tf`:

```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "terraform-state"
    storage_account_name = "terraformstate123"
    container_name       = "tfstate"
    key                  = "azure/terraform.tfstate"
  }
}
```

## Suporte

Para dúvidas ou problemas, abra uma issue no repositório.