# ==============================================================================
# versions.tf - Definição de versões dos providers Terraform
# ==============================================================================
# Este arquivo define as versões dos providers e módulos utilizados
# Recomenda-se fixar versões para garantir consistência entre execuções
# ==============================================================================

terraform {
  # Versão mínima do Terraform requerida
  required_version = ">= 1.0.0"

  # Configuração de backend para armazenamento do state
  # Para produção, use remote backend (Azure Blob, S3, GCS, etc.)
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}