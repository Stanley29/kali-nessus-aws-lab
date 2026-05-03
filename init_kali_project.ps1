Write-Host "=== Initializing Kali + Nessus Terraform Project ==="

# Create folders
New-Item -ItemType Directory -Force -Path "terraform" | Out-Null
New-Item -ItemType Directory -Force -Path "scripts" | Out-Null

Write-Host "[1/5] Creating Terraform files..."

# main.tf
@"
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.3.0"
}

provider "aws" {
  region = var.aws_region
}
"@ | Set-Content -Path "terraform/main.tf"

# variables.tf
@"
variable "aws_region" {
  default = "eu-north-1"
}

variable "key_name" {
  default = "HrSolution_Key_Pair"
}

variable "kali_ami" {
  default = "ami-000ba5351c9c219db"
}
"@ | Set-Content -Path "terraform/variables.tf"

# outputs.tf
@"
output "kali_public_ip" {
  value = aws_instance.kali.public_ip
}
"@ | Set-Content -Path "terraform/outputs.tf"

# ec2-kali.tf
@"
resource "aws_security_group" "kali_sg" {
  name        = "kali_sg"
  description = "Allow SSH, Nessus, HTTP, HTTPS, RDP"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8834
    to_port     = 8834
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "kali" {
  ami           = var.kali_ami
  instance_type = "t3.medium"
  key_name      = var.key_name
  security_groups = [aws_security_group.kali_sg.name]

  user_data = file("${path.module}/../scripts/user-data.sh")

  tags = {
    Name = "kali-nessus"
  }
}
"@ | Set-Content -Path "terraform/ec2-kali.tf"

Write-Host "[2/5] Creating user-data script..."

# user-data.sh
@"
#!/bin/bash
apt update -y
apt install -y wget

cd /tmp
wget https://www.tenable.com/downloads/api/v2/pages/nessus/files/Nessus-10.12.0-debian10_amd64.deb

dpkg -i Nessus-10.12.0-debian10_amd64.deb || apt install -f -y

systemctl enable nessusd
systemctl start nessusd
"@ | Set-Content -Path "scripts/user-data.sh"

Write-Host "[3/5] Project structure created."
Write-Host "[4/5] Terraform files ready."
Write-Host "[5/5] Done."

Write-Host ""
Write-Host "Next steps:"
Write-Host "cd terraform"
Write-Host "terraform init"
Write-Host "terraform apply"
Write-Host ""
Write-Host "=== COMPLETE ==="
