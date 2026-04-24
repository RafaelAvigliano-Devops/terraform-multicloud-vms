# ==============================================================================
# main.tf - Recursos principais da AWS
# ==============================================================================

# ============================================
# VPC
# ============================================

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-vpc"
      Environment = var.environment
      Project     = var.project_name
    },
    var.tags
  )
}

# ============================================
# Internet Gateway
# ============================================

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-igw"
      Environment = var.environment
    },
    var.tags
  )
}

# ============================================
# Subnets
# ============================================

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-public-subnet"
      Environment = var.environment
      Type        = "Public"
    },
    var.tags
  )
}

resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = var.availability_zone

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-private-subnet"
      Environment = var.environment
      Type        = "Private"
    },
    var.tags
  )
}

# ============================================
# Route Tables
# ============================================

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-public-rt"
      Environment = var.environment
    },
    var.tags
  )
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# ============================================
# Security Groups
# ============================================

resource "aws_security_group" "vm" {
  name        = "${var.project_name}-${var.environment}-sg"
  description = "Security Group para VMs"
  vpc_id      = aws_vpc.main.id

  # Allow RDP (Windows)
  ingress {
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "RDP for Windows VMs"
  }

  # Allow SSH (Linux)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH for Linux VMs"
  }

  # Allow HTTP
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP"
  }

  # Allow HTTPS
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS"
  }

  # Allow all outbound
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound"
  }

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-sg"
      Environment = var.environment
    },
    var.tags
  )
}

# ============================================
# Elastic IP
# ============================================

resource "aws_eip" "main" {
  count = var.vm_count
  domain = "vpc"

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-eip-${count.index + 1}"
      Environment = var.environment
      VMNumber    = count.index + 1
    },
    var.tags
  )
}

# ============================================
# Network Interfaces
# ============================================

resource "aws_network_interface" "main" {
  count = var.vm_count

  subnet_id       = aws_subnet.public.id
  security_groups = [aws_security_group.vm.id]

  attachment {
    instance     = aws_instance.main[count.index].id
    device_index = 0
  }

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-nic-${count.index + 1}"
      Environment = var.environment
      VMNumber    = count.index + 1
    },
    var.tags
  )
}

# ============================================
# EC2 Instances
# ============================================

resource "aws_instance" "main" {
  count = var.vm_count

  ami           = var.os_type == "Windows" ? data.aws_ami.windows.id : data.aws_ami.linux.id
  instance_type = var.instance_type
  subnet_id     = aws_subnet.public.id

  # Key pair para acesso
  key_name = var.os_type == "Windows" ? aws_key_pair.main.id : aws_key_pair.main.id

  # Security Group
  vpc_security_group_ids = [aws_security_group.vm.id]

  # User data para Windows/Linux
  user_data = var.os_type == "Windows" ? base64encode(templatefile("${path.module}/userdata-windows.tpl", {
    hostname = "${var.project_name}-${var.environment}-vm-${count.index + 1}"
  })) : base64encode(templatefile("${path.module}/userdata-linux.tpl", {
    hostname = "${var.project_name}-${var.environment}-vm-${count.index + 1}"
  }))

  # Root disk
  root_block_device {
    volume_size = 30
    volume_type = "gp2"
    encrypted   = var.encrypted
  }

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-vm-${count.index + 1}"
      Environment = var.environment
      Project     = var.project_name
      VMNumber    = count.index + 1
      OSType      = var.os_type
    },
    var.tags
  )
}

# ============================================
# EBS Volumes (Data Disks)
# ============================================

resource "aws_ebs_volume" "data" {
  count = var.vm_count

  size           = var.data_disk_size_gb
  type           = var.data_disk_type
  encrypted      = var.encrypted
  availability_zone = var.availability_zone

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-data-disk-${count.index + 1}"
      Environment = var.environment
      VMNumber    = count.index + 1
      DiskType    = "Data"
    },
    var.tags
  )
}

resource "aws_volume_attachment" "data" {
  count = var.vm_count

  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.data[count.index].id
  instance_id = aws_instance.main[count.index].id
}

# ============================================
# Key Pair
# ============================================

resource "aws_key_pair" "main" {
  key_name   = "${var.project_name}-${var.environment}-key"
  public_key = fileexists(var.ssh_public_key_path) ? file(var.ssh_public_key_path) : ""
}

# ============================================
# Data Sources para AMIs
# ============================================

data "aws_ami" "windows" {
  count = var.os_type == "Windows" ? 1 : 0

  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["Windows_Server-2022-English-Full-Base-*"]
  }
}

data "aws_ami" "linux" {
  count = var.os_type == "Linux" ? 1 : 0

  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# ============================================
# AWS Backup (se habilitado)
# ============================================

resource "aws_backup_plan" "main" {
  count = var.enable_backup ? 1 : 0

  name = "${var.project_name}-${var.environment}-backup-plan"

  rule {
    name             = "DailyBackup"
    target_vault_name = aws_backup_vault.main[0].name
    schedule {
      cron_expression = "cron(0 5 ? * * *)"
    }
    lifecycle {
      delete_after = var.backup_retention_days
    }
  }

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-backup-plan"
      Environment = var.environment
    },
    var.tags
  )
}

resource "aws_backup_vault" "main" {
  count = var.enable_backup ? 1 : 0

  name = "${var.project_name}-${var.environment}-backup-vault"

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-backup-vault"
      Environment = var.environment
    },
    var.tags
  )
}

resource "aws_backup_selection" "main" {
  count = var.enable_backup ? 1 : 0

  name         = "${var.project_name}-${var.environment}-backup-selection"
  plan_id      = aws_backup_plan.main[0].id
  backup_vault_name = aws_backup_vault.main[0].name

  resource_type = ["EC2"]

  condition {
    tag {
      key   = "Environment"
      value = var.environment
    }
  }
}

# ============================================
# Instance Scheduler (se habilitado)
# ==========================================

resource "aws_schemas_schema" "scheduler" {
  count = var.enable_auto_shutdown ? 1 : 0

  name = "${var.project_name}-${var.environment}-scheduler"
  type = "Schedule"
}

# ============================================
# CloudWatch Scheduled Actions
# ============================================

resource "aws_instance" "main" {
  # ... (existing code above)

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_schedule" "stop_instances" {
  count = var.enable_auto_shutdown ? 1 : 0

  scheduled_action_name = "${var.project_name}-${var.environment}-stop"
  min_size              = 0
  max_size              = 0
  desired_capacity      = 0
  recurrence            = "cron(0 ${format("%02d", tonumber(split(":", var.shutdown_time)[0]))} * * ? *)"
}

resource "aws_autoscaling_schedule" "start_instances" {
  count = var.enable_auto_shutdown ? 1 : 0

  scheduled_action_name = "${var.project_name}-${var.environment}-start"
  min_size              = 1
  max_size              = var.vm_count
  desired_capacity      = var.vm_count
  recurrence            = "cron(0 ${format("%02d", tonumber(split(":", var.startup_time)[0]))} * * ? *)"
}