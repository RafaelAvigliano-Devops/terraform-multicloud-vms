# ==============================================================================
# main.tf - Recursos principais do GCP
# ==============================================================================

# ============================================
# VPC Network
# ============================================

resource "google_compute_network" "main" {
  name                    = "${var.project_name}-${var.environment}-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  mtu = 1460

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

resource "google_compute_subnetwork" "main" {
  name          = "${var.project_name}-${var.environment}-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.gcp_region
  network       = google_compute_network.main.id

  # Enable Private Google Access
  private_ip_google_access = true

  # Secondary range para pods (se necessário)
  secondary_ip_range {
    range_name    = "pod-range"
    ip_cidr_range = "10.1.0.0/16"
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
# Firewall Rules
# ============================================

resource "google_compute_firewall" "allow_rdp" {
  name          = "${var.project_name}-${var.environment}-allow-rdp"
  network       = google_compute_network.main.name
  direction     = "INGRESS"
  priority      = 1000

  allow {
    protocol = "tcp"
    ports    = ["3389"]
  }

  source_ranges = ["0.0.0.0/0"]

  target_tags = ["windows"]

  description = "Allow RDP for Windows VMs"
}

resource "google_compute_firewall" "allow_ssh" {
  name          = "${var.project_name}-${var.environment}-allow-ssh"
  network       = google_compute_network.main.name
  direction     = "INGRESS"
  priority      = 1000

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]

  target_tags = ["linux"]

  description = "Allow SSH for Linux VMs"
}

resource "google_compute_firewall" "allow_internal" {
  name          = "${var.project_name}-${var.environment}-allow-internal"
  network       = google_compute_network.main.name
  direction     = "INGRESS"
  priority      = 65534

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }
  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }
  allow {
    protocol = "icmp"
  }

  source_ranges = [var.network_cidr]

  description = "Allow internal traffic"
}

# ============================================
# Static External IP
# ============================================

resource "google_compute_address" "main" {
  count = var.vm_count

  name   = "${var.project_name}-${var.environment}-ip-${count.index + 1}"
  region = var.gcp_region

  labels = merge(
    {
      Environment = var.environment
      VMNumber    = count.index + 1
    },
    var.tags
  )
}

# ============================================
# Instance Templates
# ============================================

resource "google_compute_instance_template" "windows" {
  count = var.os_type == "Windows" ? 1 : 0

  name        = "${var.project_name}-${var.environment}-windows-template"
  description = "Windows VM Template"

  machine_type = var.machine_type

  # Boot disk
  disk {
    boot         = true
    disk_size_gb = 50
    disk_type    = "pd-standard"
    auto_delete  = true

    image = "windows-cloud/windows-server-2022-dc-v20240110"
    type  = "pd-standard"
  }

  # Network interface
  network_interface {
    subnetwork = google_compute_subnetwork.main.id

    access_config {
      nat_ip       = google_compute_address.main[0].id
      network_tier = "PREMIUM"
    }
  }

  # Service account
  service_account {
    scopes = ["cloud-platform"]
  }

  # Metadata
  metadata = {
    windows-keys = "${var.admin_username}:${var.admin_password}"
  }

  tags = concat(
    ["windows", "http-server", "https-server"],
    keys(var.tags)
  )

  labels = merge(
    {
      Environment = var.environment
      Project     = var.project_name
      OSType      = "Windows"
    },
    var.tags
  )

  scheduling {
    preemptible = false
    on_host_maintenance = "MIGRATE"
    automatic_restart = true
  }
}

resource "google_compute_instance_template" "linux" {
  count = var.os_type == "Linux" ? 1 : 0

  name        = "${var.project_name}-${var.environment}-linux-template"
  description = "Linux VM Template"

  machine_type = var.machine_type

  # Boot disk
  disk {
    boot         = true
    disk_size_gb = 30
    disk_type    = "pd-standard"
    auto_delete  = true

    image = "ubuntu-os-cloud/ubuntu-2204-lts"
    type  = "pd-standard"
  }

  # Network interface
  network_interface {
    subnetwork = google_compute_subnetwork.main.id

    access_config {
      nat_ip       = google_compute_address.main[0].id
      network_tier = "PREMIUM"
    }
  }

  # Service account
  service_account {
    scopes = ["cloud-platform"]
  }

  # Startup script
  metadata = {
    startup-script = <<-EOT
      #!/bin/bash
      echo "${var.admin_username}:${var.admin_password}" | chpasswd
    EOT
  }

  tags = concat(
    ["linux", "http-server", "https-server"],
    keys(var.tags)
  )

  labels = merge(
    {
      Environment = var.environment
      Project     = var.project_name
      OSType      = "Linux"
    },
    var.tags
  )

  scheduling {
    preemptible = false
    on_host_maintenance = "MIGRATE"
    automatic_restart = true
  }
}

# ============================================
# Managed Instance Group
# ============================================

resource "google_compute_instance_group_manager" "main" {
  count = var.vm_count

  name = "${var.project_name}-${var.environment}-igm-${count.index + 1}"

  base_instance_name = "${var.project_name}-${var.environment}-vm"
  zone               = var.gcp_zone

  instance_template = var.os_type == "Windows" ? google_compute_instance_template.windows[0].id : google_compute_instance_template.linux[0].id

  target_size = 1

  named_port {
    name = "http"
    port = 80
  }

  named_port {
    name = "https"
    port = 443
  }

  labels = merge(
    {
      Environment = var.environment
      Project     = var.project_name
      VMNumber    = count.index + 1
    },
    var.tags
  )
}

# ============================================
# Data Disks
# ============================================

resource "google_compute_disk" "data" {
  count = var.vm_count

  name  = "${var.project_name}-${var.environment}-data-disk-${count.index + 1}"
  type  = var.data_disk_type
  zone  = var.gcp_zone
  size  = var.data_disk_size_gb

  labels = merge(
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
# Cloud Storage Bucket para Backup
# ============================================

resource "google_storage_bucket" "backup" {
  count = var.enable_backup ? 1 : 0

  name          = "${var.project_name}-${var.environment}-backup-${var.project_id}"
  location      = var.gcp_region
  storage_class = "STANDARD"

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      age = var.backup_retention_days
    }
    action {
      type = "Delete"
    }
  }

  labels = merge(
    {
      Environment = var.environment
      Project     = var.project_name
      Purpose     = "Backup"
    },
    var.tags
  )
}

# ============================================
# Cloud Scheduler para Auto-Shutdown
# ============================================

resource "google_cloud_scheduler_job" "stop_vm" {
  count = var.enable_auto_shutdown ? var.vm_count : 0

  name        = "${var.project_name}-${var.environment}-stop-vm-${count.index + 1}"
  description = "Schedule to stop VM"
  schedule    = "cron(${format("%02d", tonumber(split(":", var.shutdown_time)[0]))} * * * *)"
  time_zone   = "America/Sao_Paulo"
  region      = var.gcp_region

  http_target {
    http_method = "POST"
    uri         = "https://compute.googleapis.com/compute/v1/projects/${var.project_id}/zones/${var.gcp_zone}/instances/${google_compute_instance_group_manager.main[count.index].instance_names[0]}/stop"

    oauth_token = true
  }
}

resource "google_cloud_scheduler_job" "start_vm" {
  count = var.enable_auto_shutdown ? var.vm_count : 0

  name        = "${var.project_name}-${var.environment}-start-vm-${count.index + 1}"
  description = "Schedule to start VM"
  schedule    = "cron(${format("%02d", tonumber(split(":", var.startup_time)[0]))} * * * *)"
  time_zone   = "America/Sao_Paulo"
  region      = var.gcp_region

  http_target {
    http_method = "POST"
    uri         = "https://compute.googleapis.com/compute/v1/projects/${var.project_id}/zones/${var.gcp_zone}/instances/${google_compute_instance_group_manager.main[count.index].instance_names[0]}/start"

    oauth_token = true
  }
}