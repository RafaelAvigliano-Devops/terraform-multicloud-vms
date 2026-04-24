# ==============================================================================
# outputs.tf - Definição de outputs do projeto AWS
# ==============================================================================

# ============================================
# Outputs da VPC
# ============================================

output "vpc_id" {
  description = "ID da VPC criada"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR da VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "IDs das subnets públicas"
  value       = [aws_subnet.public.id]
}

output "private_subnet_ids" {
  description = "IDs das subnets privadas"
  value       = [aws_subnet.private.id]
}

# ============================================
# Outputs das Instâncias
# ============================================

output "instance_ids" {
  description = "IDs das instâncias EC2"
  value       = aws_instance.main[*].id
  sensitive   = true
}

output "instance_names" {
  description = "Nomes das instâncias EC2"
  value       = aws_instance.main[*].tags.Name
}

output "instance_public_ips" {
  description = "IPs públicos das instâncias"
  value       = aws_instance.main[*].public_ip
}

output "instance_private_ips" {
  description = "IPs privados das instâncias"
  value       = aws_instance.main[*].private_ip
}

# ============================================
# Outputs dos Discos
# ============================================

output "data_volume_ids" {
  description = "IDs dos volumes EBS de dados"
  value       = aws_ebs_volume.data[*].id
}

output "data_volume_names" {
  description = "Nomes dos volumes EBS de dados"
  value       = aws_ebs_volume.data[*].tags.Name
}

# ============================================
# Outputs do Security Group
# ============================================

output "security_group_id" {
  description = "ID do Security Group"
  value       = aws_security_group.vm.id
}

# ============================================
# Outputs do Backup
# ============================================

output "backup_plan_id" {
  description = "ID do Backup Plan"
  value       = try(aws_backup_plan.main[0].id, null)
}

output "backup_vault_name" {
  description = "Nome do Backup Vault"
  value       = try(aws_backup_vault.main[0].name, null)
}

# ============================================
# Outputs de resumo
# ============================================

output "vm_count" {
  description = "Quantidade de instâncias"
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

output "aws_region" {
  description = "Região AWS"
  value       = var.aws_region
}