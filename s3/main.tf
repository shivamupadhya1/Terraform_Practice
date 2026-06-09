terraform {
  backend "s3" {
    bucket       = "terraform-vpc-bucket-045600205243"
    key          = "s3/terraform.tfmain"
    region       = "us-east-1"
    use_lockfile = true
  }
}

resource "aws_s3_bucket" "main" {
  bucket = "shivam-terraform-lab"
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.main.id
  versioning_configuration {
    status = "Enabled"
  }
}