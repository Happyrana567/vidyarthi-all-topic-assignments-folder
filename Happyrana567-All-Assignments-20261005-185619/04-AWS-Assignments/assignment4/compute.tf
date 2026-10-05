resource "aws_key_pair" "admin" {
  key_name   = "happy-a4-admin"
  public_key = file(pathexpand(var.ssh_public_key_path))
}
resource "aws_instance" "bastion" {
  ami                         = "ami-0045d7fc2ad003464" # Canonical Ubuntu 24.04, amd64, us-east-1, 2026-09-23
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public_a.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  key_name                    = aws_key_pair.admin.key_name
  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }
  root_block_device {
    encrypted   = true
    volume_size = 8
    volume_type = "gp3"
  }
  user_data  = file("${path.module}/scripts/bastion.sh")
  depends_on = [aws_route.public_internet, aws_route_table_association.public_a]
  tags       = { Name = "happy-a4-bastion" }
}
resource "aws_launch_template" "redis" {
  name                   = "happy-a4-redis"
  image_id               = "ami-0045d7fc2ad003464"
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.admin.key_name
  vpc_security_group_ids = [aws_security_group.redis.id]
  iam_instance_profile { name = aws_iam_instance_profile.redis.name }
  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }
  block_device_mappings {
    device_name = "/dev/sda1"
    ebs {
      encrypted             = true
      volume_size           = 8
      volume_type           = "gp3"
      delete_on_termination = true
    }
  }
  user_data = base64encode(templatefile("${path.module}/scripts/redis.sh.tftpl", {
    backup_bucket         = aws_s3_bucket.backups.id
    password_parameter    = aws_ssm_parameter.redis_password.name
    status_app_base64     = filebase64("${path.module}/scripts/redis_status.py")
    status_service_base64 = filebase64("${path.module}/scripts/redis-status.service")
  }))
  tag_specifications {
    resource_type = "instance"
    tags          = { Name = "happy-a4-redis", Project = "happy-assignment4", Owner = "Happyrana567", ManagedBy = "Terraform" }
  }
  tag_specifications {
    resource_type = "volume"
    tags          = { Name = "happy-a4-redis-volume", Project = "happy-assignment4", ManagedBy = "Terraform" }
  }
}
resource "aws_autoscaling_group" "redis" {
  # Let the scaling policy own capacity after the initial two-node deployment.
  lifecycle { ignore_changes = [desired_capacity] }
  name                = "happy-a4-redis-asg"
  min_size            = 2
  desired_capacity    = 2
  max_size            = 4
  vpc_zone_identifier = [aws_subnet.private_a.id, aws_subnet.private_b.id]

  health_check_type         = "EC2"
  health_check_grace_period = 900
  default_instance_warmup   = 300
  wait_for_capacity_timeout = "20m"

  launch_template {
    id      = aws_launch_template.redis.id
    version = tostring(aws_launch_template.redis.latest_version)
  }
  tag {
    key                 = "Name"
    value               = "happy-a4-redis"
    propagate_at_launch = true
  }
  depends_on = [aws_route.private_internet, aws_route_table_association.private_a, aws_route_table_association.private_b, aws_iam_role_policy.redis, aws_network_acl_rule.private_out_https, aws_network_acl_rule.private_in_replies]
}

resource "aws_autoscaling_policy" "redis_cpu" {
  name                      = "happy-a4-redis-cpu"
  autoscaling_group_name    = aws_autoscaling_group.redis.name
  policy_type               = "TargetTrackingScaling"
  estimated_instance_warmup = 300
  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value     = 60
    disable_scale_in = true # Do not automatically delete nodes holding lab data.
  }
}
