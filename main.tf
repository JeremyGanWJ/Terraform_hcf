# The same network as the eight console steps, as code.
# Run:  terraform init && terraform plan && terraform apply
# Undo: terraform destroy

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "profile" {
  default = "default"
}

variable "expected_account" {
  default = "448621739363"
}

provider "aws" {
  region              = "ap-southeast-2"
  profile             = var.profile
  allowed_account_ids = [var.expected_account] # refuses to run against any other account

  default_tags {
    tags = {
      Project   = "vpc-learning"
      ManagedBy = "terraform"
    }
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

# Step 1: the VPC (AWS creates the main route table with 10.0.0.0/16 -> local)
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "learning-vpc" }
}

# Step 2: public subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true
  tags                    = { Name = "learning-public" }
}

# Step 3: private subnet (no explicit association: it uses the main route table)
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]
  tags              = { Name = "learning-private" }
}

# Steps 4 + 5: create the internet gateway and attach it to the VPC
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "learning-igw" }
}

# Steps 6 + 7: public route table with 0.0.0.0/0 -> igw
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "learning-public-rt" }
}

# Step 8: subnet association
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

output "vpc_id" { value = aws_vpc.main.id }
output "public_subnet_id" { value = aws_subnet.public.id }
output "private_subnet_id" { value = aws_subnet.private.id }
output "internet_gateway_id" { value = aws_internet_gateway.igw.id }
output "public_route_table_id" { value = aws_route_table.public.id }
output "main_route_table_id" { value = aws_vpc.main.main_route_table_id }
