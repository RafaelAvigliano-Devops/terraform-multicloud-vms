# ==============================================================================
# variables.tf - Definição de variáveis do projeto Azure
# ==============================================================================
# Variáveis utilizadas para configurar o provisionamento de VMs
# Defina valores padrão seguros e use arquivos tfvars para personalização
# ==============================================================================

# ============================================
# Variáveis de autenticação
# ============================================

variable "subscription_id" {
  description = "ID da subscription do Azure"
  type        = string
  default     = ""
  sensitive   = true # Não exibe no output
}

variable "tenant_id" {
  description = "ID do tenant do Azure AD"
  type        = string
  default     = ""
  sensitive   = true
}

variable "client_id" {
  description = "Client ID do Service Principal"
  type        = string
  default     = ""
  sensitive   = true
}

variable "client_secret" {
  description = "Client Secret do Service Principal"
  type        = string
  default     = ""
  sensitive   = true
}

variable "subscription_id_secondary" {
  description = "ID da subscription secundária (opcional)"
  type        = string
  default     = ""
}

# ============================================
# Variáveis de ambiente
# ============================================

variable "environment" {
  description = "Ambiente de deployment: dev ou prod"
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "O ambiente deve ser 'dev' ou 'prod'."
  }
}

variable "project_name" {
  description = "Nome do projeto para nomenclatura de recursos"
  type        = string
  default     = "multicloud"
}

variable "location" {
  description = "Região do Azure para provisionamento"
  type        = string
  default     = "brazilsouth"
}

# ============================================
# Variáveis de rede
# ============================================

variable "virtual_network_address_space" {
  description = "Espaço de endereçamento da VNet"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_address_prefix" {
  description = "Prefixo da subnet para as VMs"
  type        = string
  default     = "10.0.1.0/24"
}

# ============================================
# Variáveis de VM
# ============================================

variable "vm_size" {
  description = "Tamanho da VM (SKU)"
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Nome do usuário administrador"
  type        = string
  default     = "adminuser"
}

variable "admin_password" {
  description = "Senha do usuário administrador"
  type        = string
  default     = ""
  sensitive   = true
}

variable "os_type" {
  description = "Sistema operacional: Windows ou Linux"
  type        = string
  default     = "Windows"
  validation {
    condition     = contains(["Windows", "Linux"], var.os_type)
    error_message = "O tipo de OS deve ser 'Windows' ou 'Linux'."
  }
}

variable "vm_count" {
  description = "Quantidade de VMs a serem criadas"
  type        = number
  default     = 1
}

# ============================================
# Variáveis de storage (discos)
# ============================================

variable "data_disk_size_gb" {
  description = "Tamanho do disco de dados em GB"
  type        = number
  default     = 50
}

variable "data_disk_type" {
  description = "Tipo do disco: Standard_LRS, Premium_LRS, StandardSSD_LRS"
  type        = string
  default     = "Standard_LRS"
}

variable "enable_managed_disk" {
  description = "Usar Managed Disks em vez de Unmanaged"
  type        = bool
  default     = true
}

# ============================================
# Variáveis de backup
# ============================================

variable "enable_backup" {
  description = "Habilitar backup automatizado"
  type        = bool
  default     = true
}

variable "backup_policy_name" {
  description = "Nome da política de backup"
  type        = string
  default     = "DailyBackup"
}

variable "backup_retention_days" {
  description = "Dias de retenção do backup"
  type        = number
  default     = 7
}

# ============================================
# Variáveis de desligamento automático
# ============================================

variable "enable_auto_shutdown" {
  description = "Habilitar desligamento automático de VMs"
  type        = bool
  default     = false
}

variable "shutdown_time" {
  description = "Hora para desligamento automático (formato UTC: 19:00)"
  type        = string
  default     = "19:00"
}

variable "startup_time" {
  description = "Hora para ligar automaticamente (formato UTC: 07:00)"
  type        = string
  default     = "07:00"
}

variable "timezone" {
  description = "Fuso horário para agendamento"
  type        = string
  default     = "E. South America Standard Time"
}

# ============================================
# Tags
# ============================================

variable "tags" {
  description = "Tags personalizadas para recursos"
  type        = map(string)
  default     = {}
}