variable "name" {
  description = "VPC Name tag."
  type        = string
}
variable "cidr_block" {
  description = "VPC IPv4 CIDR block."
  type        = string
  validation {
    condition     = can(cidrnetmask(var.cidr_block))
    error_message = "Provide a valid IPv4 CIDR block."
  }
}
variable "tags" {
  description = "Additional VPC tags."
  type        = map(string)
  default     = {}
}
