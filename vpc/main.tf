provider "aws" {
  region = "ap-south-1"
}
terraform {
  backend "s3" {
    bucket       = "terraform-vpc-bucket-045600205243"
    key          = "terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}
resource "aws_vpc" "main" {
  cidr_block = "12.0.0.0/16"
}

resource "aws_subnet" "main_pub_sn" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "12.0.1.0/24"
}
resource "aws_subnet" "main_pvt_sn" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "12.0.2.0/24"
}

resource "aws_route_table" "main_pub_rt" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "Main Public Route Table"
  }
}

resource "aws_route_table" "main_pvt_rt" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "Main Private Route Table"
  }
}

resource "aws_internet_gateway" "main_ig" {
  vpc_id = aws_vpc.main.id

}

resource "aws_route" "main_public" {
  route_table_id         = aws_route_table.main_pub_rt.id
  gateway_id             = aws_internet_gateway.main_ig.id
  destination_cidr_block = "0.0.0.0/0"
}

resource "aws_route_table_association" "main_rt_ass" {
  route_table_id = aws_route_table.main_pub_rt.id
  subnet_id      = aws_subnet.main_pub_sn.id
}

resource "aws_eip" "nat" {
  domain = "vpc"
}

resource "aws_nat_gateway" "main_nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.main_pub_sn.id

  tags = {
    Name = "main-nat"
  }
}

resource "aws_route" "private" {
  route_table_id         = aws_route_table.main_pvt_rt.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main_nat.id
}

resource "aws_route_table_association" "main_pvt_rt_ass" {
  route_table_id = aws_route_table.main_pvt_rt.id
  subnet_id      = aws_subnet.main_pvt_sn.id
}