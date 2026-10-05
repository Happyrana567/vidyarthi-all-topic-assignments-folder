variable "name" {
  description = "Security group name."
  type        = string
}
variable "vpc_id" {
  description = "VPC for the security group."
  type        = string
}
variable "ingress_rules" {
  description = "Inbound IPv4 rules; empty means no inbound access."
  type = list(object({
    description = string
    protocol    = string
    from_port   = number
    to_port     = number
    cidr_blocks = list(string)
  }))
  default = []
}
variable "egress_rules" {
  description = "Outbound IPv4 rules."
  type = list(object({
    description = string
    protocol    = string
    from_port   = number
    to_port     = number
    cidr_blocks = list(string)
  }))
  default = []
}
variable "tags" {
  description = "Additional security group tags."
  type        = map(string)
  default     = {}
}
