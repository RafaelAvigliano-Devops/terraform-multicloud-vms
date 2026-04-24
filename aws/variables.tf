# ==============================================================================
# variables.tf - Definição de variáveis do projeto AWS
# ==============================================================================

# ============================================
# Variáveis de autenticação
# ============================================

variable "aws_region" {
  description = "Região principal da AWS"
  type        = string
  default     = "us-east-1"
}

variable "aws_region_secondary" {
  description = "Região secundária da AWS (opcional)"
  type        = string
  default     = "us-east-2"
}

variable "aws_profile" {
  description = "Profile AWS para autenticação"
  type        = string
  default     = "default"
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

variable "vpc_cidr" {
  description = "CIDR da VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR da subnet pública"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR da subnet privada"
  type        = string
  default     = "10.0.2.0/24"
}

variable "availability_zone" {
  description = "Zona de disponibilidade"
  type        = string
  default     = "us-east-1a"
}

# ============================================
# Variáveis de VM
# ============================================

variable "instance_type" {
  description = "Tipo da instância EC2"
  type        = string
  default     = "t3.small"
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
  description = "Quantidade de instâncias"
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
  description = "Tipo do disco: gp2, gp3, io1, st1, sc1"
  type        = string
  default     = "gp2"
}

variable "encrypted" {
  description = "Criptografar discos"
  type        = bool
  default     = true
}

# ============================================
# Variáveis de backup
# ============================================

variable "enable_backup" {
  description = "Habilitar backup automatizado via AWS Backup"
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
  description = "Habilitar Instance Scheduler"
  type        = bool
  default     = false
}

variable "shutdown_time" {
  description = "Hora para desligamento (formato UTC: 19:00)"
  type        = string
  default     = "19:00"
}

variable "startup_time" {
  description = "Hora para ligar (formato UTC: 07:00)"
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