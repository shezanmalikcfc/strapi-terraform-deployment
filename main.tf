########################################
# Terraform & Providers
########################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

########################################
# Default VPC & Subnets
########################################

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default_subnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

########################################
# SSH Key (reads your .pub key)
########################################

data "local_file" "ssh_key" {
  filename = var.public_key_path
}

resource "aws_key_pair" "strapi_key" {
  key_name   = "strapi-aws-key"
  public_key = data.local_file.ssh_key.content
}

########################################
# Security Group (SSH + Strapi)
########################################

resource "aws_security_group" "strapi_sg" {
  name        = "strapi-sg"
  description = "Allow SSH and Strapi HTTP access"
  vpc_id      = data.aws_vpc.default.id

  # SSH
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # in real life: restrict to your IP
  }

  # Strapi on port 1337
  ingress {
    description = "Strapi HTTP"
    from_port   = 1337
    to_port     = 1337
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # All outbound
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "strapi-sg"
  }
}

########################################
# Latest Amazon Linux 2023 AMI (non-ECS)
########################################

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

########################################
# EC2 Instance
########################################

resource "aws_instance" "strapi_ec2" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type

  subnet_id = element(data.aws_subnets.default_subnets.ids, 0)

  vpc_security_group_ids = [aws_security_group.strapi_sg.id]
  key_name               = aws_key_pair.strapi_key.key_name

  # Root disk big enough for Node + Strapi deps
  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  # Bootstrap EC2 with Node 20, tmux, swap, etc.
  user_data = file("${path.module}/user_data.sh")

  tags = {
    Name = "strapi-ec2-final"
  }
}
