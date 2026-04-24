# ==============================================================================
# outputs.tf - Definição de outputs do projeto Oracle Cloud
# ==============================================================================

# ============================================
# Outputs da VCN
# ============================================

output "vcn_id" {
  description = "ID da VCN"
  value       = oci_core_vcn.main.id
}

output "vcn_name" {
  description = "Nome da VCN"
  value       = oci_core_vcn.main.display_name
}

output "vcn_cidr" {
  description = "CIDR da VCN"
  value       = oci_core_vcn.main.cidr_block
}

output "subnet_id" {
  description = "ID da subnet"
  value       = oci_core_subnet.main.id
}

output "subnet_name" {
  description = "Nome da subnet"
  value       = oci_core_subnet.main.display_name
}

# ============================================
# Outputs das Instâncias
# ============================================

output "instance_ids" {
  description = "OCs das instâncias"
  value       = oci_core_instance.main[*].id
  sensitive   = true
}

output "instance_names" {
  description = "Nomes das instâncias"
  value       = oci_core_instance.main[*].display_name
}

output "instance_public_ips" {
  description = "IPs públicos das instâncias"
  value       = oci_core_instance.main[*].public_ip
}

output "instance_private_ips" {
  description = "IPs privados das instâncias"
  value       = oci_core_instance.main[*].private_ip
}

# ============================================
# Outputs dos Discos
# ============================================

output "data_volume_ids" {
  description = "IDs dos volumes de dados"
  value       = oci_core_volume.data[*].id
}

output "data_volume_names" {
  description = "Nomes dos volumes de dados"
  value       = oci_core_volume.data[*].display_name
}

# ============================================
# Outputs do Security Group
# ============================================

output "security_list_id" {
  description = "ID da Security List"
  value       = oci_core_security_list.main.id
}

# ============================================
# Outputs do Internet Gateway
# ============================================

output "internet_gateway_id" {
  description = "ID do Internet Gateway"
  value       = oci_core_internet_gateway.main.id
}

# ============================================
# Outputs do Backup
# ============================================

output "backup_policy_id" {
  description = "ID da política de backup"
  value       = try(oci_core_volume_backup_policy.backup[0].id, null)
}

output "backup_policy_name" {
  description = "Nome da política de backup"
  value       = try(oci_core_volume_backup_policy.backup[0].display_name, null)
}

output "backup_destination_id" {
  description = "ID do destino de backup"
  value       = try(oci_blockstorage_backup_destination.main[0].id, null)
}

# ============================================
# Outputs de resumo
# ============================================

output "vm_count" {
  description = "Quantidade de VMs"
  value       = var.vm_count
}

output "environment" {
  description = "Ambiente de deployment"
  value       = var.environment
}

output "os_type" {
  description = "Tipo de sistema operacional"
  value       = var.os_type
}

output "oci_region" {
  description = "Região OCI"
  value       = var.oci_region
}

output "shape" {
  description = "Shape das instâncias"
  value       = var.shape
}