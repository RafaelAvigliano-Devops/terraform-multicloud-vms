# ==============================================================================
# outputs.tf - Definição de outputs do projeto GCP
# ==============================================================================

# ============================================
# Outputs da VPC
# ============================================

output "network_id" {
  description = "ID da rede VPC"
  value       = google_compute_network.main.id
}

output "network_name" {
  description = "Nome da rede VPC"
  value       = google_compute_network.main.name
}

output "subnet_id" {
  description = "ID da subnet"
  value       = google_compute_subnetwork.main.id
}

output "subnet_name" {
  description = "Nome da subnet"
  value       = google_compute_subnetwork.main.name
}

# ============================================
# Outputs das VMs
# ============================================

output "instance_group_manager_ids" {
  description = "IDs dos Managed Instance Groups"
  value       = google_compute_instance_group_manager.main[*].id
}

output "instance_group_manager_names" {
  description = "Nomes dos Managed Instance Groups"
  value       = google_compute_instance_group_manager.main[*].name
}

output "instance_template_ids" {
  description = "IDs dos Instance Templates"
  value       = var.os_type == "Windows" ? google_compute_instance_template.windows[*].id : google_compute_instance_template.linux[*].id
}

# ============================================
# Outputs dos IPs
# ============================================

output "external_ip_addresses" {
  description = "IPs externos estáticos"
  value       = google_compute_address.main[*].address
}

# ============================================
# Outputs dos Discos
# ============================================

output "data_disk_ids" {
  description = "IDs dos discos de dados"
  value       = google_compute_disk.data[*].id
}

output "data_disk_names" {
  description = "Nomes dos discos de dados"
  value       = google_compute_disk.data[*].name
}

# ============================================
# Outputs do Firewall
# ============================================

output "firewall_rules" {
  description = "Regras de firewall criadas"
  value       = {
    rdp       = google_compute_firewall.allow_rdp.name
    ssh       = google_compute_firewall.allow_ssh.name
    internal  = google_compute_firewall.allow_internal.name
  }
}

# ============================================
# Outputs do Backup
# ============================================

output "backup_bucket_name" {
  description = "Nome do bucket de backup"
  value       = try(google_storage_bucket.backup[0].name, null)
}

output "backup_bucket_url" {
  description = "URL do bucket de backup"
  value       = try(google_storage_bucket.backup[0].url, null)
}

# ============================================
# Outputs do Auto-Shutdown
# ============================================

output "stop_job_names" {
  description = "Nomes dos jobs de parada"
  value       = try(google_cloud_scheduler_job.stop_vm[*].name, [])
}

output "start_job_names" {
  description = "Nomes dos jobs de inicialização"
  value       = try(google_cloud_scheduler_job.start_vm[*].name, [])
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

output "gcp_region" {
  description = "Região GCP"
  value       = var.gcp_region
}

output "gcp_zone" {
  description = "Zona GCP"
  value       = var.gcp_zone
}