terraform {
  backend "s3" {
    bucket       = "happy-assignment4-tfstate-178371640161"
    key          = "assignment4/bootstrap.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
