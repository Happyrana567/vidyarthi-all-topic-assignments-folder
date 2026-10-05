variable "name" {
  description = "EC2 Name tag."
  type        = string
}
variable "ami_id" {
  description = "AMI ID in the deployment region."
  type        = string
}
variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}
variable "subnet_id" {
  description = "Subnet for the instance."
  type        = string
}
variable "security_group_ids" {
  description = "Security groups to attach to the instance."
  type        = list(string)
}
variable "tags" {
  description = "Additional EC2 tags."
  type        = map(string)
  default     = {}
}
variable "use_spot" {
  description = "Choose a one-time Spot instance instead of On-Demand."
  type        = bool
  default     = false
}
