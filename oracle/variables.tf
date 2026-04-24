# ==============================================================================
# variables.tf - Definição de variáveis do projeto Oracle Cloud
# ==============================================================================

# ============================================
# Variáveis de autenticação
# ============================================

variable "tenancy_ocid" {
  description = "OCID do Tenancy"
  type        = string
  default     = ""
  sensitive   = true
}

variable "user_ocid" {
  description = "OCID do usuário"
  type        = string
  default     = ""
  sensitive   = true
}

variable "api_fingerprint" {
  description = "Fingerprint da chave API"
  type        = string
  default     = ""
  sensitive   = true
}

variable "private_key_path" {
  description = "Caminho para a chave API privada"
  type        = string
  default     = ""
}

variable "oci_region" {
  description = "Região principal da OCI"
  type        = string
  default     = "sa-saopaulo-1"
}

variable "oci_region_secondary" {
  description = "Região secundária da OCI"
  type        = string
  default     = "sa-vinhedo-1"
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

variable "vcn_cidr" {
  description = "CIDR da VCN"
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

variable "shape" {
  description = "Shape da instância (VM.Standard2.1, etc.)"
  type        = string
  default     = "VM.Standard2.1"
}

variable "admin_username" {
  description = "Nome do usuário administrador"
  type        = string
  default     = "opc"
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
  default     = "Linux"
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
  description = "Tipo do disco: NVMe, HDD, SSD"
  type        = string
  default     = "NVMe"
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