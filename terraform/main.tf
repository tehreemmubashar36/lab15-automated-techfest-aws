terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_vpc" "techfest_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "techfest-vpc"
  }
}

resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.techfest_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "techfest-public-subnet-1"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.techfest_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = true

  tags = {
    Name = "techfest-public-subnet-2"
  }
}

resource "aws_internet_gateway" "techfest_igw" {
  vpc_id = aws_vpc.techfest_vpc.id

  tags = {
    Name = "techfest-igw"
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.techfest_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.techfest_igw.id
  }

  tags = {
    Name = "techfest-public-route-table"
  }
}

resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_security_group" "web_sg" {
  name        = "techfest-web-sg"
  description = "Allow SSH and HTTP traffic"
  vpc_id      = aws_vpc.techfest_vpc.id

  ingress {
    description = "SSH from approved IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["4.240.39.192/32"]
  }

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "techfest-web-sg"
  }
}

resource "aws_key_pair" "techfest_key" {
  key_name   = "techfest-key"
  public_key = file("/home/codespace/.ssh/techfest_key.pub")

  tags = {
    Name = "techfest-key"
  }
}

resource "aws_instance" "web_server" {
  count         = var.instance_count
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type

  subnet_id = element(
    [aws_subnet.public_1.id, aws_subnet.public_2.id],
    count.index % 2
  )

  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  key_name                    = aws_key_pair.techfest_key.key_name
  associate_public_ip_address = true

  tags = {
    Name = "techfest-web-${count.index + 1}"
  }
}

resource "aws_instance" "load_balancer" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public_1.id
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  key_name                    = aws_key_pair.techfest_key.key_name
  associate_public_ip_address = true

  tags = {
    Name = "techfest-load-balancer"
  }
}
