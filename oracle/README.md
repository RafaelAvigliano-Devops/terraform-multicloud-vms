# Oracle Cloud Infrastructure Terraform - Provisionamento de VMs

## Visão Geral
Este diretório contém os arquivos Terraform para provisionamento de VMs Windows e Linux na Oracle Cloud Infrastructure (OCI).

## Estrutura de Arquivos

| Arquivo | Descrição |
|---------|-----------|
| `versions.tf` | Definição de versões dos providers Terraform |
| `providers.tf` | Configuração do provider OCI e autenticação |
| `variables.tf` | Definição de todas as variáveis do projeto |
| `main.tf` | Recursos principais (Compute, VCN, Block Volumes) |
| `outputs.tf` | Outputs expostos para uso externo |

## Pré-Requisitos

1. **Terraform** >= 1.0.0 instalado
2. **OCI CLI** instalado e configurado
3. **API Keys** do usuário configuradas

### Configuração de Credenciais

#### 1. Gere as API Keys
1. Acesse o Console OCI
2. Vá para Identity > Users > [Seu Usuário]
3. Em API Keys, clique em "Add API Key"
4. Baixe a chave privada e anote o fingerprint

#### 2. Configure o Terraform
```bash
# Variáveis de ambiente
export OCI_TENANCY_OCID="ocid1.tenancy.oc1..."
export OCI_USER_OCID="ocid1.user.oc1..."
export OCI_FINGERPRINT="xx:xx:xx:..."
export OCI_REGION="sa-saopaulo-1"
export OCI_PRIVATE_KEY_PATH="/path/to/private_key.pem"
```

#### 3. Permissões Necessárias
O usuário deve ter as seguintes políticas:
- `manage virtual-network-family` no compartment
- `manage instance-family` no compartment
- `manage volume-family` no compartment

## Como Usar

### 1. Inicializar o Terraform
```bash
cd oracle
terraform init
```

### 2. Criar arquivo de variáveis
Crie um arquivo `terraform.tfvars`:

```hcl
# terraform.tfvars
tenancy_ocid         = "ocid1.tenancy.oc1..."
user_ocid            = "ocid1.user.oc1..."
api_fingerprint      = "xx:xx:xx:..."
private_key_path     = "/path/to/private_key.pem"
compartment_ocid     = "ocid1.compartment.oc1..."
environment          = "dev"
project_name         = "meuprojeto"
oci_region           = "sa-saopaulo-1"
shape                = "VM.Standard2.1"
admin_username       = "opc"
os_type              = "Linux"
vm_count             = 1
data_disk_size_gb    = 50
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
| `tenancy_ocid` | string | - | OCID do Tenancy |
| `user_ocid` | string | - | OCID do usuário |
| `oci_region` | string | "sa-saopaulo-1" | Região OCI |
| `compartment_ocid` | string | - | OCID do Compartment |
| `environment` | string | "dev" | Ambiente: dev ou prod |
| `shape` | string | "VM.Standard2.1" | Shape da VM |
| `os_type` | string | "Linux" | Windows ou Linux |
| `vm_count` | number | 1 | Quantidade de VMs |
| `vcn_cidr` | string | "10.0.0.0/16" | CIDR da VCN |
| `data_disk_size_gb` | number | 50 | Tamanho do disco |
| `enable_backup` | bool | true | Habilitar backup |
| `backup_retention_days` | number | 7 | Dias de retenção |
| `enable_auto_shutdown` | bool | false | Desligamento automático |

## Recursos Criados

### Rede
- VCN (Virtual Cloud Network)
- Internet Gateway
- Route Table
- Security List (RDP/SSH/HTTP/HTTPS)
- Subnet
- Public IPs

### Compute
- Instances (Windows/Linux)
- Shapes configuráveis
- Block Volumes para dados

### Backup
- Volume Backup Policy
- Object Storage como destino
- Retenção de 7 dias

### Auto-Shutdown
- OCI Functions para scheduling
- Agendamento de stop/start

## Boas Práticas

1. **State remoto**: Use Object Storage para state
2. **Criptografia**: Use Vault para secrets
3. **Rede**: Use Security Lists restritivas
4. **Backup**: Configure Cross Region backup
5. **Tags**: Use para organização e custo

## Exemplo de Backend Remoto

Adicione ao arquivo `versions.tf`:

```hcl
terraform {
  backend "s3" {
    bucket = "terraform-state-bucket"
    key    = "oracle/terraform.tfstate"
    region = "us-east-1"
  }
}
```

## Shapes Disponíveis

- **Standard**: VM.Standard2.1, VM.Standard2.2
- **Dense**: VM.DenseIO2.8, VM.DenseIO2.16
- **GPU**: VM.GPU3.8, VM.GPU3.16

## Suporte

Para dúvidas ou problemas, abra uma issue no repositório.