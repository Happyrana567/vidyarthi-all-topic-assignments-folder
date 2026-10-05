# ALB serves HTTP status only; Redis TCP remains accessible through bastion.
resource "aws_lb" "redis" {
  name               = "happy-a4-redis-alb"
  internal           = true
  load_balancer_type = "application"
  subnets            = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  security_groups    = [aws_security_group.alb.id]

  tags = { Name = "happy-a4-redis-alb" }
}
resource "aws_lb_target_group" "redis_http" {
  name        = "happy-a4-redis-http-tg"
  port        = 8080
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = aws_vpc.main.id
  health_check {
    protocol            = "HTTP"
    path                = "/health"
    port                = "traffic-port"
    matcher             = "200"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    interval            = 15
  }
}
resource "aws_lb_listener" "redis" {
  load_balancer_arn = aws_lb.redis.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.redis_http.arn
  }
}

# Register Redis HTTP status instances with the ALB target group.
resource "aws_autoscaling_attachment" "redis_alb" {
  autoscaling_group_name = aws_autoscaling_group.redis.name
  lb_target_group_arn    = aws_lb_target_group.redis_http.arn
  depends_on             = [aws_lb_listener.redis]
}
