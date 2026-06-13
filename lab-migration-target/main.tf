# 1. Official HashiCorp Provider Requirements Block
terraform {
  required_version = ">= 1.2.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# 2. Configure the AWS Provider Instance
provider "aws" {
  region = "us-east-1"
}

# 3. Create a Custom Target VPC for Migrations
resource "aws_vpc" "migration_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Name = "lab-migration-vpc"
  }
}

# 4. Create an Internet Gateway to route external replication traffic
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.migration_vpc.id

  tags = {
    Name = "lab-migration-igw"
  }
}

# 5. Build a Public Staging Subnet (Where AWS MGN sits)
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.migration_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "lab-mgn-staging-subnet"
  }
}

# 6. Establish a Route Table to associate the IGW to our Subnet
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.migration_vpc.id

  route {
    cidr_block = "0.0.0.0/24"
    gateway_id = aws_internet_gateway.gw.id
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# 7. Create a Security Group to allow replication data and secure access
resource "aws_security_group" "migration_sg" {
  name        = "allow_migration_traffic"
  description = "Allows SSH and replication traffic vectors"
  vpc_id      = aws_vpc.migration_vpc.id

  # Inbound: SSH Management
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # For laboratory sandbox speed; narrow down in enterprise
  }

  # Inbound: Web Traffic access post-migration testing
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound: Open connection for bootstrapping updates
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}