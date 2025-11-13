# Terraform demo - TechEazy DevOps Project
provider "aws" {
  region = "ap-south-1"
}

resource "aws_s3_bucket" "tech_eazy_demo" {
  bucket = "tech-eazy-demo-bucket-shrinivas"
  tags = {
    Name        = "TechEazyDemoBucket"
    Environment = "Dev"
  }
}
