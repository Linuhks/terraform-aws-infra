resource "aws_vpc" "vpc" {
  cidr_block = "10.0.0.0/16"

  tags = var.vpc_tags
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = var.vpc_tags
}

resource "aws_subnet" "subnet-public-a" {
  cidr_block              = "10.0.0.0/20"
  vpc_id                  = aws_vpc.vpc.id
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = merge(var.vpc_tags, { Name = "subnet-public-a" })
}

resource "aws_subnet" "subnet-public-b" {
  cidr_block              = "10.0.16.0/20"
  vpc_id                  = aws_vpc.vpc.id
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = merge(var.vpc_tags, { Name = "subnet-public-b" })
}

resource "aws_subnet" "subnet-private" {
  cidr_block        = "10.0.128.0/20"
  vpc_id            = aws_vpc.vpc.id
  availability_zone = "us-east-1a"

  tags = merge(var.vpc_tags, { Name = "subnet-private" })
}

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = var.vpc_tags
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.subnet-public-a.id

  tags = var.vpc_tags

  depends_on = [aws_internet_gateway.igw]
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = merge(var.vpc_tags, { Name = "rt-public" })
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = merge(var.vpc_tags, { Name = "rt-private" })
}

resource "aws_route_table_association" "public-a" {
  subnet_id      = aws_subnet.subnet-public-a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public-b" {
  subnet_id      = aws_subnet.subnet-public-b.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.subnet-private.id
  route_table_id = aws_route_table.private.id
}
