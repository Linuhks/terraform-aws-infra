data "aws_vpc" "vpc" {
  id = aws_vpc.vpc.id
}

data "aws_subnet" "subnet-public-a" {
  id = aws_subnet.subnet-public-a.id
}

data "aws_subnet" "subnet-public-b" {
  id = aws_subnet.subnet-public-b.id
}

data "aws_subnet" "subnet-private" {
  id = aws_subnet.subnet-private.id
}
