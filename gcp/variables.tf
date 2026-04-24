# ==============================================================================
# variables.tf - Definição de variáveis do projeto GCP
# ==============================================================================

# ============================================
# Variáveis de projeto
# ============================================

variable "project_id" {
  description = "ID do projeto GCP"
  type        = string
  default     = ""
}

variable "gcp_region" {
  description = "Região principal do GCP"
  type        = string
  default     = "us-central1"
}

variable "gcp_zone" {
  description = "Zona principal do GCP"
  type        = string
  default     = "us-central1-a"
}

variable "gcp_region_secondary" {
  description = "Região secundária do GCP"
  type        = string
  default     = "us-east1"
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
  description = "Nome do projeto para nomenclatura"
  type        = string
  default     = "multicloud"
}

# ============================================
# Variáveis de rede
# ============================================

variable "network_cidr" {
  description = "CIDR da rede VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR da subnet"
  type        = string
  default     = "10.0.1.0/24"
}

# ============================================
# Variáveis de VM
# ============================================

variable "machine_type" {
  description = "Tipo da máquina Compute Engine"
  type        = string
  default     = "e2-medium"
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
  description = "Quantidade de VMs"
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
  description = "Tipo do disco: pd-standard, pd-ssd, pd-balanced"
  type        = string
  default     = "pd-standard"
}

variable "disk_encryption" {
  description = "Tipo de criptografia: PMCRYPT, GoogleManaged, CustomerManaged"
  type        = string
  default     = "GoogleManaged"
}

# ============================================
# Variáveis de backup
# ============================================

variable "enable_backup" {
  description = "Habilitar backup automatizado"
  type        = bool
  default     = true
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
  description = "Habilitar agendamento de desligamento"
  type        = bool
  default     = false
}

variable "shutdown_time" {
  description = "Hora para desligamento (formato UTC)"
  type        = string
  default     = "19:00"
}

variable "startup_time" {
  description = "Hora para ligar (formato UTC)"
  type        = string
  default     = "07:00"
}

# ============================================
# Tags
# ============================================

variable "tags" {
  description = "Tags personalizadas"
  type        = map(string)
  default     = {}
}