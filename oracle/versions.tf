# ==============================================================================
# versions.tf - Definição de versões dos providers Terraform
# ==============================================================================

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    oracle = {
      source  = "oracle/oci"
      version = "~> 5.0"
    }
  }
}