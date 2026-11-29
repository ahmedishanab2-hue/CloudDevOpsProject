terraform {
  backend "s3" {
    bucket         = "cloud-devopsproject-terraform-state"
    key            = "cloud-devopsproject/dev/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "cloud-devopsproject-terraform-locks"
  }
}
