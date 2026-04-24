# ==============================================================================
# providers.tf - Configuração do Provider AWS
# ==============================================================================

provider "aws" {
  # Região padrão
  region = var.aws_region

  # Credenciais podem ser definidas via:
  # - Variáveis de ambiente AWS_ACCESS_KEY_ID e AWS_SECRET_ACCESS_KEY
  # - Arquivo ~/.aws/credentials
  # - Profile específico
  # - IAM Role (em instâncias EC2)

  # Alias para profile alternativo (se necessário)
  alias = "primary"
}

# Provider para região secundária
provider "aws" {
  alias  = "secondary"
  region = var.aws_region_secondary
}