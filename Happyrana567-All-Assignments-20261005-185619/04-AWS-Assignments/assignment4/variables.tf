variable "admin_cidr" {
  description = "Administrator public IPv4 /32 for bastion SSH; supplied with -var."
  type        = string
  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && endswith(var.admin_cidr, "/32")
    error_message = "Supply a valid IPv4 /32, never 0.0.0.0/0."
  }
}
variable "ssh_public_key_path" {
  description = "Existing local public key; its private key stays outside the repository."
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}
