resource "aws_security_group" "bastion" {
  name        = "happy-a4-bastion-sg"
  description = "SSH from administrator only"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "happy-a4-bastion-sg" }
}
resource "aws_vpc_security_group_ingress_rule" "bastion_ssh" {
  security_group_id = aws_security_group.bastion.id
  cidr_ipv4         = var.admin_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}
resource "aws_vpc_security_group_egress_rule" "bastion_out" {
  security_group_id = aws_security_group.bastion.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
resource "aws_security_group" "redis" {
  # Keep the security-group identity used by the existing Redis instances.
  lifecycle { ignore_changes = [description] }
  name        = "happy-a4-redis-sg"
  description = "Redis and SSH from bastion; HTTP status from ALB and bastion"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "happy-a4-redis-sg" }
}
resource "aws_vpc_security_group_ingress_rule" "redis_bastion" {
  security_group_id            = aws_security_group.redis.id
  referenced_security_group_id = aws_security_group.bastion.id
  from_port                    = 6379
  to_port                      = 6379
  ip_protocol                  = "tcp"
}
resource "aws_vpc_security_group_ingress_rule" "redis_ssh" {
  security_group_id            = aws_security_group.redis.id
  referenced_security_group_id = aws_security_group.bastion.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}
resource "aws_vpc_security_group_egress_rule" "redis_out" {
  security_group_id = aws_security_group.redis.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
resource "aws_network_acl" "private" {
  vpc_id     = aws_vpc.main.id
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  tags       = { Name = "happy-a4-private-nacl" }
}
# NACLs are stateless: allow internal traffic and external ephemeral replies.
resource "aws_network_acl_rule" "private_in_vpc" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 100
  egress         = false
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = "10.0.0.0/16"
}
resource "aws_network_acl_rule" "private_in_replies" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 110
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}
resource "aws_network_acl_rule" "private_out_vpc" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 100
  egress         = true
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = "10.0.0.0/16"
}
resource "aws_network_acl_rule" "private_out_http" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 110
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}
resource "aws_network_acl_rule" "private_out_https" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 120
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

# Internal ALB forwards HTTP requests to the Redis status application.
resource "aws_security_group" "alb" {
  name        = "happy-a4-alb-sg"
  description = "Internal HTTP status through bastion"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "happy-a4-alb-sg" }
}
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.bastion.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}
resource "aws_vpc_security_group_egress_rule" "alb_targets" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.redis.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}
resource "aws_vpc_security_group_ingress_rule" "redis_status_alb" {
  security_group_id            = aws_security_group.redis.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}
resource "aws_vpc_security_group_ingress_rule" "redis_status_bastion" {
  security_group_id            = aws_security_group.redis.id
  referenced_security_group_id = aws_security_group.bastion.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}
