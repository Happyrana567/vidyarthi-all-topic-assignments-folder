module "vpc" {
  source     = "./modules/vpc"
  name       = "${var.project_name}-vpc"
  cidr_block = var.vpc_cidr
}

module "subnet" {
  for_each = var.subnets
  source   = "./modules/subnet"

  name              = "${var.project_name}-subnet-${each.key}"
  vpc_id            = module.vpc.id
  cidr_block        = each.value.cidr_block
  availability_zone = each.value.availability_zone
}

module "security_group" {
  source = "./modules/security_group"
  name   = "${var.project_name}-sg"
  vpc_id = module.vpc.id

  ingress_rules = []
  egress_rules = [{
    description = "Outbound traffic within this assignment VPC"
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = [module.vpc.cidr_block]
  }]
}

module "instance" {
  source             = "./modules/instance"
  name               = "${var.project_name}-ec2"
  ami_id             = var.ami_id
  instance_type      = var.instance_type
  use_spot           = var.use_spot
  subnet_id          = module.subnet[var.instance_subnet_key].id
  security_group_ids = [module.security_group.id]
}
