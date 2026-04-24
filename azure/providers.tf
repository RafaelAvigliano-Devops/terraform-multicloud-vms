# ==============================================================================
# providers.tf - Configuração do Provider Azure
# ==============================================================================
# Configura a autenticação e conexão com o Azure
# O provider pode usar variáveis de ambiente, Service Principal ou Managed Identity
# ==============================================================================

provider "azurerm" {
  # Habilita recursos que utilizam API REST do Azure
  features {}

  # Subscription ID - pode ser definido via variável de ambiente ARM_SUBSCRIPTION_ID
  subscription_id = var.subscription_id

  # Tenant ID - pode ser definido via variável de ambiente ARM_TENANT_ID
  tenant_id = var.tenant_id

  # Client ID - pode ser definido via variável de ambiente ARM_CLIENT_ID
  client_id = var.client_id

  # Client Secret - pode ser definido via variável de ambiente ARM_CLIENT_SECRET
  client_secret = var.client_secret

  # Alias para o provider (útil quando há múltiplas subscriptions)
  alias = "primary"
}

# Provider alternativo para subscription secundária (se necessário)
provider "azurerm" {
  alias           = "secondary"
  subscription_id = var.subscription_id_secondary
  features        = {}
}