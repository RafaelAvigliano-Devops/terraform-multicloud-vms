# ==============================================================================
# main.tf - Recursos principais do Azure
# ==============================================================================
# Este arquivo contém a definição de todos os recursos Terraform para Azure:
# - Resource Group
# - Virtual Network e Subnet
# - Network Security Groups
# - Virtual Machines (Windows/Linux)
# - Managed Disks
# - Backup Recovery Vault
# - Auto-shutdown Schedule
# ==============================================================================

# ============================================
# Resource Group
# ============================================

resource "azurerm_resource_group" "main" {
  # Nome: prefixo + ambiente + resource-group
  name     = "${var.project_name}-${var.environment}-rg"
  location = var.location

  # Tags padrão + personalizadas
  tags = merge(
    {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
    },
    var.tags
  )
}

# ============================================
# Virtual Network
# ============================================

resource "azurerm_virtual_network" "main" {
  name                = "${var.project_name}-${var.environment}-vnet"
  address_space       = [var.virtual_network_address_space]
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  tags = merge(
    {
      Environment = var.environment
      Project     = var.project_name
    },
    var.tags
  )
}

# ============================================
# Subnet
# ============================================

resource "azurerm_subnet" "main" {
  name                 = "${var.project_name}-${var.environment}-subnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.subnet_address_prefix]
}

# ============================================
# Network Security Group
# ============================================

resource "azurerm_network_security_group" "main" {
  name                = "${var.project_name}-${var.environment}-nsg"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  # Regras de segurança
  security_rule {
    name                       = "Allow-RDP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
    description                = "Allow RDP for Windows VMs"
  }

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
    description                = "Allow SSH for Linux VMs"
  }

  security_rule {
    name                       = "Allow-All-Outbound"
    priority                   = 65000
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
    description                = "Allow all outbound traffic"
  }

  tags = merge(
    {
      Environment = var.environment
      Project     = var.project_name
    },
    var.tags
  )
}

# ============================================
# Subnet Association com NSG
# ============================================

resource "azurerm_subnet_network_security_group_association" "main" {
  subnet_id                 = azurerm_subnet.main.id
  network_security_group_id = azurerm_network_security_group.main.id
}

# ============================================
# Public IP para VMs
# ============================================

resource "azurerm_public_ip" "main" {
  count = var.vm_count

  name                = "${var.project_name}-${var.environment}-pip-${count.index + 1}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  allocation_method   = "Dynamic"
  sku                 = "Basic"

  tags = merge(
    {
      Environment = var.environment
      Project     = var.project_name
      VMNumber    = count.index + 1
    },
    var.tags
  )
}

# ============================================
# Network Interface Cards (NIC)
# ============================================

resource "azurerm_network_interface" "main" {
  count = var.vm_count

  name                = "${var.project_name}-${var.environment}-nic-${count.index + 1}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  # Configuração de IP privado
  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.main.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.main[count.index].id
  }

  tags = merge(
    {
      Environment = var.environment
      Project     = var.project_name
      VMNumber    = count.index + 1
    },
    var.tags
  )
}

# ============================================
# Managed Disk (Disco de Dados)
# ============================================

resource "azurerm_managed_disk" "data" {
  count = var.vm_count

  name                 = "${var.project_name}-${var.environment}-data-disk-${count.index + 1}"
  location             = azurerm_resource_group.main.location
  resource_group_name  = azurerm_resource_group.main.name
  storage_account_type = var.data_disk_type
  disk_size_gb         = var.data_disk_size_gb
  create_option        = "Empty"
  disk_encryption_set_id = var.enable_managed_disk ? null : null

  tags = merge(
    {
      Environment = var.environment
      Project     = var.project_name
      VMNumber    = count.index + 1
      DiskType    = "Data"
    },
    var.tags
  )
}

# ============================================
# Virtual Machines
# ============================================

resource "azurerm_windows_virtual_machine" "windows" {
  count = var.os_type == "Windows" ? var.vm_count : 0

  name                = "${var.project_name}-${var.environment}-win-vm-${count.index + 1}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  size                = var.vm_size

  # Credenciais admin
  admin_username = var.admin_username
  admin_password = var.admin_password

  # Network Interface
  network_interface_ids = [azurerm_network_interface.main[count.index].id]

  # OS Disk
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # Imagem do Windows
  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    product   = "WindowsServer"
    sku       = "2022-datacenter"
    version   = "latest"
  }

  tags = merge(
    {
      Environment = var.environment
      Project     = var.project_name
      VMNumber    = count.index + 1
      OSType      = "Windows"
    },
    var.tags
  )
}

resource "azurerm_linux_virtual_machine" "linux" {
  count = var.os_type == "Linux" ? var.vm_count : 0

  name                = "${var.project_name}-${var.environment}-lin-vm-${count.index + 1}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  size                = var.vm_size

  # Credenciais admin
  admin_username = var.admin_username
  admin_password = var.admin_password

  # Network Interface
  network_interface_ids = [azurerm_network_interface.main[count.index].id]

  # OS Disk
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # Imagem do Linux (Ubuntu)
  source_image_reference {
    publisher = "Canonical"
    product   = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  disable_password_authentication = false

  tags = merge(
    {
      Environment = var.environment
      Project     = var.project_name
      VMNumber    = count.index + 1
      OSType      = "Linux"
    },
    var.tags
  )
}

# ============================================
# Anexar disco de dados à VM
# ============================================

resource "azurerm_virtual_machine_data_disk_attachment" "data" {
  count = var.vm_count

  managed_disk_id    = azurerm_managed_disk.data[count.index].id
  virtual_machine_id = var.os_type == "Windows" ? azurerm_windows_virtual_machine.windows[count.index].id : azurerm_linux_virtual_machine.linux[count.index].id
  lun                = count.index + 10
  caching            = "ReadWrite"
}

# ============================================
# Backup Recovery Vault (se habilitado)
# ============================================

resource "azurerm_recovery_services_vault" "backup" {
  count = var.enable_backup ? 1 : 0

  name                = "${var.project_name}-${var.environment}-vault"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "Standard"

  soft_delete_enabled = true

  tags = merge(
    {
      Environment = var.environment
      Project     = var.project_name
      Purpose     = "Backup"
    },
    var.tags
  )
}

# ============================================
# Backup Policy (7 dias de retenção)
# ============================================

resource "azurerm_backup_policy_vm" "daily_backup" {
  count = var.enable_backup ? 1 : 0

  name                = "${var.backup_policy_name}-${var.backup_retention_days}-days"
  resource_group_name = azurerm_resource_group.main.name
  recovery_vault_name = azurerm_recovery_services_vault.backup[0].name

  # Frequência diária
  backup {
    frequency = "Daily"
    time      = "23:00"
  }

  # Retenção diária (7 dias)
  daily_retention {
    days = var.backup_retention_days
  }

  # Semanas de retenção (opcional)
  weekly_retention {
    days        = ["Sunday"]
    weeks_count = 1
  }
}

# ============================================
# Proteger VMs com Backup
# ==============================================

resource "azurerm_backup_protected_vm" "vm_backup" {
  count = var.enable_backup ? var.vm_count : 0

  resource_group_name = azurerm_resource_group.main.name
  recovery_vault_name = azurerm_recovery_services_vault.backup[0].name
  source_vm_id        = var.os_type == "Windows" ? azurerm_windows_virtual_machine.windows[count.index].id : azurerm_linux_virtual_machine.linux[count.index].id
  backup_policy_id    = azurerm_backup_policy_vm.daily_backup[0].id
}

# ============================================
# Auto-Shutdown Schedule (se habilitado)
# ==============================================

resource "azurerm_dev_test_global_vm_shutdown_schedule" "auto_shutdown" {
  count = var.enable_auto_shutdown ? var.vm_count : 0

  location                      = azurerm_resource_group.main.location
  virtual_machine_id            = var.os_type == "Windows" ? azurerm_windows_virtual_machine.windows[count.index].id : azurerm_linux_virtual_machine.linux[count.index].id
  enabled                       = true
  daily_recurrence_time         = var.shutdown_time
  timezone                      = var.timezone
  notification_settings {
    enabled        = true
    email_to       = ["admin@${var.project_name}.com"]
    notification_type = "Email"
  }
}