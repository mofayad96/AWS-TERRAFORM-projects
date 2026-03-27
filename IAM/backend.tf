terraform {
  backend "s3" {
    bucket = "my-terraform-state-bucket-themoosalah"
    key    = "terraform.tfstate"
    region = "eu-central-1"
  }
}