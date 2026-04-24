# ==============================================================================
# main.tf - Recursos principais da Oracle Cloud
# ==============================================================================

# ============================================
# VCN (Virtual Cloud Network)
# ============================================

resource "oci_core_vcn" "main" {
  compartment_id = var.compartment_ocid
  cidr_block     = var.vcn_cidr
  display_name   = "${var.project_name}-${var.environment}-vcn"
  dns_label      = "${var.project_name}${var.environment}vcn"

  tags = merge(
    {
      Environment = var.environment
      Project     = var.project_name
    },
    var.tags
  )
}

# ============================================
# Internet Gateway
# ============================================

resource "oci_core_internet_gateway" "main" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.main.id
  display_name   = "${var.project_name}-${var.environment}-ig"
  enabled        = true

  tags = merge(
    {
      Environment = var.environment
    },
    var.tags
  )
}

# ============================================
# Route Table
# ============================================

resource "oci_core_route_table" "main" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.main.id
  display_name   = "${var.project_name}-${var.environment}-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.main.id
  }

  tags = merge(
    {
      Environment = var.environment
    },
    var.tags
  )
}

# ============================================
# Security List
# ============================================

resource "oci_core_security_list" "main" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.main.id
  display_name   = "${var.project_name}-${var.environment}-sl"

  # Allow RDP (Windows)
  ingress_security_rules {
    protocol  = "6"
    source    = "0.0.0.0/0"
    tcp_options {
      min = 3389
      max = 3389
    }
  }

  # Allow SSH (Linux)
  ingress_security_rules {
    protocol  = "6"
    source    = "0.0.0.0/0"
    tcp_options {
      min = 22
      max = 22
    }
  }

  # Allow HTTP/HTTPS
  ingress_security_rules {
    protocol  = "6"
    source    = "0.0.0.0/0"
    tcp_options {
      min = 80
      max = 443
    }
  }

  # Allow all outbound
  egress_security_rules {
    protocol  = "all"
    destination = "0.0.0.0/0"
  }

  tags = merge(
    {
      Environment = var.environment
    },
    var.tags
  )
}

# ============================================
# Subnet
# ============================================

resource "oci_core_subnet" "main" {
  compartment_id      = var.compartment_ocid
  vcn_id              = oci_core_vcn.main.id
  cidr_block          = var.subnet_cidr
  display_name        = "${var.project_name}-${var.environment}-subnet"
  dns_label           = "${var.project_name}${var.environment}subnet"
  security_list_ids   = [oci_core_security_list.main.id]
  route_table_id      = oci_core_route_table.main.id
  dhcp_options_id     = oci_core_dhcp_options.main.id

  tags = merge(
    {
      Environment = var.environment
    },
    var.tags
  )
}

# ============================================
# DHCP Options
# ============================================

resource "oci_core_dhcp_options" "main" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.main.id
  display_name   = "${var.project_name}-${var.environment}-dhcp"

  options {
    type        = "DomainNameServer"
    server_type = "VcnLocalDnsReserved"
  }

  tags = merge(
    {
      Environment = var.environment
    },
    var.tags
  )
}

# ============================================
# Public IP
# ============================================

resource "oci_core_public_ip" "main" {
  count = var.vm_count

  compartment_id = var.compartment_ocid
  display_name   = "${var.project_name}-${var.environment}-public-ip-${count.index + 1}"
  lifetime       = "RESERVED"

  tags = merge(
    {
      Environment = var.environment
      VMNumber    = count.index + 1
    },
    var.tags
  )
}

# ============================================
# Compute Instance
# ============================================

resource "oci_core_instance" "main" {
  count = var.vm_count

  compartment_id = var.compartment_ocid
  display_name   = "${var.project_name}-${var.environment}-vm-${count.index + 1}"
  shape          = var.shape

  source_details {
    source_type = "image"
    image_id    = var.os_type == "Windows" ? data.oci_core_images.windows[0].image_id : data.oci_core_images.linux[0].image_id
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.main.id
    display_name     = "${var.project_name}-${var.environment}-vnic-${count.index + 1}"
    assign_public_ip = true
    public_ip_id     = oci_core_public_ip.main[count.index].id
    security_list_ids = [oci_core_security_list.main.id]
  }

  metadata = {
    ssh_authorized_keys = file(var.ssh_public_key_path)
    user_data           = var.os_type == "Linux" ? base64encode(templatefile("${path.module}/userdata-linux.tpl", {
      hostname = "${var.project_name}-${var.environment}-vm-${count.index + 1}"
    })) : ""
  }

  shape_config {
    ocpus         = 1
    memory_in_gbs = 12
  }

  tags = merge(
    {
      Environment = var.environment
      Project     = var.project_name
      VMNumber    = count.index + 1
      OSType      = var.os_type
    },
    var.tags
  )
}

# ============================================
# Block Volume (Data Disk)
# ============================================

resource "oci_core_volume" "data" {
  count = var.vm_count

  compartment_id = var.compartment_ocid
  display_name   = "${var.project_name}-${var.environment}-data-disk-${count.index + 1}"
  size_in_gbs    = var.data_disk_size_gb
  volume_backup_id = var.enable_backup ? oci_core_volume_backup_policy.backup[0].id : null

  volume_details {
    backup_policy_id = var.enable_backup ? oci_core_volume_backup_policy.backup[0].id : null
    source_details {
      type = "empty"
    }
  }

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
# Attach Block Volume to Instance
# ============================================

resource "oci_core_volume_attachment" "data" {
  count = var.vm_count

  compartment_id = var.compartment_ocid
  instance_id    = oci_core_instance.main[count.index].id
  volume_id      = oci_core_volume.data[count.index].id
  attachment_type = "iscsi"

  device = "/dev/oracleoci/oraclevdb"
}

# ============================================
# Data Sources para Imagens
# ============================================

data "oci_core_images" "windows" {
  count = var.os_type == "Windows" ? 1 : 0

  compartment_id = var.compartment_ocid
  operating_system = "Windows"
  operating_system_version = "Server 2022"

  shape {
    instance_shape = var.shape
  }
}

data "oci_core_images" "linux" {
  count = var.os_type == "Linux" ? 1 : 0

  compartment_id = var.compartment_ocid
  operating_system = "Oracle Linux"
  operating_system_version = "9"

  shape {
    instance_shape = var.shape
  }
}

# ============================================
# Volume Backup Policy (7 dias)
# ============================================

resource "oci_core_volume_backup_policy" "backup" {
  count = var.enable_backup ? 1 : 0

  compartment_id = var.compartment_ocid
  display_name   = "${var.project_name}-${var.environment}-backup-policy"

  backup_destination_ids = [oci_blockstorage_backup_destination.main[0].id]

  policy_rules {
    backup_type = "FULL"
    time_window = "22:00 - 23:00"
    retention_duration = "${var.backup_retention_days}d"
    day_of_month = "*"
    month = "*"
    day_of_week = "*"
  }

  tags = merge(
    {
      Environment = var.environment
      Purpose     = "Backup"
    },
    var.tags
  )
}

# ============================================
# Backup Destination
# ============================================

resource "oci_blockstorage_backup_destination" "main" {
  count = var.enable_backup ? 1 : 0

  compartment_id = var.compartment_ocid
  display_name   = "${var.project_name}-${var.environment}-backup-dest"

  destination_type = "OBJECT_STORAGE"

  object_storage_details {
    url = "https://<bucket-name>.objectstorage.${var.oci_region}.oraclecloud.com"
  }

  tags = merge(
    {
      Environment = var.environment
      Purpose     = "Backup"
    },
    var.tags
  )
}

# ============================================
# Instance Schedule (Auto-Shutdown)
# ============================================

resource "oci_functions_function" "scheduler" {
  count = var.enable_auto_shutdown ? 1 : 0

  compartment_id = var.compartment_ocid
  display_name   = "${var.project_name}-${var.environment}-scheduler"

  source {
    image = "fnproject/fn-node:latest"
  }

  config = {
    SCHEDULE_STOP = var.shutdown_time
    SCHEDULE_START = var.startup_time
    COMPARTMENT_OCID = var.compartment_ocid
  }
}