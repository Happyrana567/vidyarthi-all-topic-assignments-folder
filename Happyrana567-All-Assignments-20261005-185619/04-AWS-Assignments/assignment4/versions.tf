terraform {
  required_version = "= 1.16.4"
  backend "s3" {
    bucket       = "happy-assignment4-tfstate-178371640161"
    key          = "assignment4/infrastructure.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "= 3.7.2"
    }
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
