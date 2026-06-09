terraform {
  backend "s3" {
    bucket       = "terraform-vpc-bucket-045600205243"
    key          = "ec2-sg/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}
provider "aws" {
  region = "us-east-1"
}


resource "aws_security_group" "tf_sg" {
  name = "tf_sg"

  ingress {
    from_port   = "22"
    to_port     = "22"
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = "80"
    to_port     = "80"
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = "0"
    to_port     = "0"
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  lifecycle {
  ignore_changes = all
}
}

resource "aws_instance" "web-server" {

  ami                    = "ami-00e801948462f718a"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.tf_sg.id]
  key_name               = aws_key_pair.my_key.key_name
  tags = {
    Name = "web-server"
  }
}

resource "aws_key_pair" "my_key" {
  key_name   = "terraform-key"
  public_key = file("id_rsa.pub")
}