terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.0.0"

  backend "s3" {
    bucket = "hybrid-terraform-state-bucket"
    key    = "state.terraform.tfstate" # Path within the bucket
    region = "ap-southeast-1"
  }
}

# Provider
provider "aws" {
  region = "ap-southeast-1"
}

# New IAM user
resource "aws_iam_user" "new_user" {
  name = "loy-hybrid"
}

# Policy of the IAM user
resource "aws_iam_user_policy_attachment" "fulls3attachment" {
  user       = aws_iam_user.new_user.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}


# VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

#Instance
resource "aws_instance" "instance" {
  ami                    = "ami-0933f1385008d33c4"
  instance_type          = "t2.micro"
  key_name               = "private-key"
  vpc_security_group_ids = [aws_security_group.allow_ssh_icmp.id]
  subnet_id              = aws_subnet.public.id
}

# add aws sg
resource "aws_security_group" "allow_ssh_icmp" {
  name        = "allow_ssh_icmp"
  description = "Allow SSH, ICMP, and WireGuard"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "ICMP (ping)"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "WireGuard"
    from_port   = 51820
    to_port     = 51820
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

//S3 resources
resource "aws_s3_bucket" "storage_backup" {
  bucket = "loy-backup-bucket"
}

# Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
}


# Public Subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
}

# Private Subnet
resource "aws_subnet" "private" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.2.0/24"
}

# Public Route Table (Internet access)
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

# Associate Public Subnet
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}
