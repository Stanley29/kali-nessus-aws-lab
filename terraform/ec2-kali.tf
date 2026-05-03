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

  user_data = file("/../scripts/user-data.sh")

  tags = {
    Name = "kali-nessus"
  }
}
