terraform {
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "~> 6.0"

    }
  }
}
provider "aws" {
    region = var.aws_region_primary
    alias = "primary"
}
provider "aws" {
    region = var.aws_region_secondary
    alias = "secondary"
  
}