# ==============================================================================
# providers.tf - Configuração do Provider GCP
# ==============================================================================

provider "google" {
  project = var.project_id
  region  = var.gcp_region
  zone    = var.gcp_zone

  # Credenciais podem ser definidas via:
  # - Variáveis de ambiente GOOGLE_APPLICATION_CREDENTIALS
  # - Arquivo de service account
  # - Application Default Credentials (ADC)

  alias = "primary"
}

provider "google-beta" {
  project = var.project_id
  region  = var.gcp_region
  zone    = var.gcp_zone

  alias = "primary"
}

# Provider para região secundária
provider "google" {
  alias  = "secondary"
  project = var.project_id
  region  = var.gcp_region_secondary
}