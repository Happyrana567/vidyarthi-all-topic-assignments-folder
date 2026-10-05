terraform {
  required_version = "= 1.16.4"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.61.0"
    }
  }
}
provider "aws" {
  region              = "us-east-1"
  allowed_account_ids = ["178371640161"]
  default_tags {
    tags = {
      Project   = "happy-assignment4"
      ManagedBy = "Terraform"
      Owner     = "Happyrana567"
    }
  }
}
