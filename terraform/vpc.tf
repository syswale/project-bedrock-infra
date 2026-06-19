# 1. VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name    = "project-bedrock-vpc"
    Project = "karatu-2025-capstone"
  }
}

# 2. Public Subnets
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true
  tags = {
    Name                     = "bedrock-public-1a"
    "kubernetes.io/role/elb" = "1"
    Project                  = "karatu-2025-capstone"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = true
  tags = {
    Name                     = "bedrock-public-1b"
    "kubernetes.io/role/elb" = "1"
    Project                  = "karatu-2025-capstone"
  }
}

# 3. Private Subnets
resource "aws_subnet" "private_1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "${var.aws_region}a"
  tags = {
    Name                              = "bedrock-private-1a"
    "kubernetes.io/role/internal-elb" = "1"
    Project                           = "karatu-2025-capstone"
  }
}

resource "aws_subnet" "private_2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "${var.aws_region}b"
  tags = {
    Name                              = "bedrock-private-1b"
    "kubernetes.io/role/internal-elb" = "1"
    Project                           = "karatu-2025-capstone"
  }
}

# 4. Internet Gateway & NAT Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name    = "bedrock-igw"
    Project = "karatu-2025-capstone"
  }
}

resource "aws_eip" "nat_eip" {
  domain = "vpc"
  tags = {
    Name    = "bedrock-nat-eip"
    Project = "karatu-2025-capstone"
  }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_1.id
  tags = {
    Name    = "bedrock-nat"
    Project = "karatu-2025-capstone"
  }
  depends_on = [aws_internet_gateway.igw]
}

# 5. Route Tables
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = {
    Name    = "bedrock-public-rt"
    Project = "karatu-2025-capstone"
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }
  tags = {
    Name    = "bedrock-private-rt"
    Project = "karatu-2025-capstone"
  }
}

# 6. Route Table Associations
resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}
resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}
resource "aws_route_table_association" "private_1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private.id
}
resource "aws_route_table_association" "private_2" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.private.id
}
