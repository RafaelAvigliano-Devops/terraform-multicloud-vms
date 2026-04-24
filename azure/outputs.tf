# ==============================================================================
# outputs.tf - Definição de outputs do projeto Azure
# ==============================================================================
# Outputs expostos para uso por outros módulos ou consulta
# ==============================================================================

# ============================================
# Outputs do Resource Group
# ============================================

output "resource_group_name" {
  description = "Nome do Resource Group criado"
  value       = azurerm_resource_group.main.name
}

output "resource_group_id" {
  description = "ID do Resource Group criado"
  value       = azurerm_resource_group.main.id
}

output "resource_group_location" {
  description = "Localização do Resource Group"
  value       = azurerm_resource_group.main.location
}

# ============================================
# Outputs da Virtual Network
# ============================================

output "virtual_network_name" {
  description = "Nome da Virtual Network"
  value       = azurerm_virtual_network.main.name
}

output "virtual_network_id" {
  description = "ID da Virtual Network"
  value       = azurerm_virtual_network.main.id
}

output "subnet_id" {
  description = "ID da Subnet"
  value       = azurerm_subnet.main.id
}

# ============================================
# Outputs das VMs
# ============================================

output "windows_vm_ids" {
  description = "IDs das VMs Windows criadas"
  value       = azurerm_windows_virtual_machine.windows[*].id
  sensitive   = true
}

output "linux_vm_ids" {
  description = "IDs das VMs Linux criadas"
  value       = azurerm_linux_virtual_machine.linux[*].id
  sensitive   = true
}

output "windows_vm_names" {
  description = "Nomes das VMs Windows criadas"
  value       = azurerm_windows_virtual_machine.windows[*].name
}

output "linux_vm_names" {
  description = "Nomes das VMs Linux criadas"
  value       = azurerm_linux_virtual_machine.linux[*].name
}

output "windows_vm_public_ips" {
  description = "IPs públicos das VMs Windows"
  value       = azurerm_public_ip.main[*].ip_address
}

output "windows_vm_private_ips" {
  description = "IPs privados das VMs Windows"
  value       = azurerm_network_interface.main[*].ip_configuration[0].private_ip_address
}

# ============================================
# Outputs dos Discos
# ============================================

output "data_disk_ids" {
  description = "IDs dos discos de dados"
  value       = azurerm_managed_disk.data[*].id
}

output "data_disk_names" {
  description = "Nomes dos discos de dados"
  value       = azurerm_managed_disk.data[*].name
}

# ============================================
# Outputs do Backup
# ============================================

output "recovery_vault_id" {
  description = "ID do Recovery Services Vault"
  value       = try(azurerm_recovery_services_vault.backup[0].id, null)
}

output "recovery_vault_name" {
  description = "Nome do Recovery Services Vault"
  value       = try(azurerm_recovery_services_vault.backup[0].name, null)
}

output "backup_policy_id" {
  description = "ID da política de backup"
  value       = try(azurerm_backup_policy_vm.daily_backup[0].id, null)
}

# ============================================
# Outputs do Auto-Shutdown
# ============================================

output "auto_shutdown_schedule_ids" {
  description = "IDs dos agendamentos de desligamento automático"
  value       = try(azurerm_dev_test_global_vm_shutdown_schedule.auto_shutdown[*].id, [])
}

# ============================================
# Outputs de resumo
# ============================================

output "vm_count" {
  description = "Quantidade de VMs criadas"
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