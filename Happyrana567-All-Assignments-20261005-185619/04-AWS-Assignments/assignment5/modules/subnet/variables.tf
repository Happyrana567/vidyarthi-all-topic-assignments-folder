variable "name" {
  description = "Subnet Name tag."
  type        = string
}
variable "vpc_id" {
  description = "Parent VPC ID."
  type        = string
}
variable "cidr_block" {
  description = "Subnet IPv4 CIDR within the parent VPC."
  type        = string
}
variable "availability_zone" {
  description = "Availability Zone for this subnet."
  type        = string
}
variable "tags" {
  description = "Additional subnet tags."
  type        = map(string)
  default     = {}
}
