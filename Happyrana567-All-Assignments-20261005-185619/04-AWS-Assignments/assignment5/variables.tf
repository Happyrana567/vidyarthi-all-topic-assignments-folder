variable "aws_region" {
  description = "AWS region for this independent assignment."
  type        = string
  default     = "us-east-1"
}
variable "aws_account_id" {
  description = "Expected AWS account; prevents deployment into another account."
  type        = string
  default     = "178371640161"
}
variable "project_name" {
  description = "Prefix for resource names and project tags."
  type        = string
  default     = "happy-assignment5"
}
variable "vpc_cidr" {
  description = "IPv4 CIDR for the VPC."
  type        = string
  default     = "10.50.0.0/16"
}
variable "subnets" {
  description = "Private subnets; the same reusable subnet module creates each one."
  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))
  default = {
    a = { cidr_block = "10.50.1.0/24", availability_zone = "us-east-1a" }
    b = { cidr_block = "10.50.2.0/24", availability_zone = "us-east-1b" }
  }
}
variable "instance_subnet_key" {
  description = "Key of the subnet used by the demo EC2 instance."
  type        = string
  default     = "a"
}
variable "ami_id" {
  description = "Ubuntu 24.04 amd64 AMI in us-east-1; supply a regional AMI if changing region."
  type        = string
  default     = "ami-0045d7fc2ad003464"
}
variable "instance_type" {
  description = "EC2 instance size."
  type        = string
  default     = "t3.micro"
}
variable "use_spot" {
  description = "Use a Spot instance for this small lab; avoids the account's exhausted On-Demand vCPU quota."
  type        = bool
  default     = true
}
