output "vpc_id" {
  description = "VPC created by the VPC module."
  value       = module.vpc.id
}
output "subnet_ids" {
  description = "Subnet IDs keyed by the reusable module instance."
  value       = { for key, subnet in module.subnet : key => subnet.id }
}
output "security_group_id" {
  description = "Security group attached to the demo instance."
  value       = module.security_group.id
}
output "instance_id" {
  description = "Demo EC2 instance ID."
  value       = module.instance.id
}
output "instance_private_ip" {
  description = "Private address of the demo EC2 instance."
  value       = module.instance.private_ip
}
