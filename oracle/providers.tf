# ==============================================================================
# providers.tf - Configuração do Provider Oracle Cloud
# ==============================================================================

provider "oci" {
  # Região principal
  region = var.oci_region

  # Tenancy OCID
  tenancy_ocid = var.tenancy_ocid

  # User OCID
  user_ocid = var.user_ocid

  # Fingerprint da chave API
  fingerprint = var.api_fingerprint

  # Private key path
  private_key_path = var.private_key_path

  # Alias
  alias = "primary"
}

# Provider para região secundária
provider "oci" {
  alias  = "secondary"
  region = var.oci_region_secondary
}