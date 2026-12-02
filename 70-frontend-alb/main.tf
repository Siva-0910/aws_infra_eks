module "ingress_alb" {
  source = "terraform-aws-modules/alb/aws"
  version = "9.16.0"
  internal = false
  name    = "${var.project}-${var.environment}-ingres-alb" #roboshop-dev-backend-alb
  vpc_id  = data.aws_ssm_parameter.vpc-id
  subnets = data.public_subnet_ids
  create_security_group = false
  security_groups = data.aws_ssm_parameter.frontend_alb_sg_id
  enable_deletion_protection = false
  tags = merge(
    {
        Name = "${var.project}-${var.environment}-frontend-alb"
    }
  )
}

resource "aws_lb_listener" "ingress_alb" {
  load_balancer_arn = module.frontend_alb.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = data.aws_ssm_parameter.acm_certificate_arn
  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/html"
      message_body = "<h1>Hello, I am from ingress ALB using HTTPS</h1>"
      status_code  = "200"
    }
  }
}

resource "aws_route53_record" "frontend_alb" {
  zone_id = var.zone_id
  name    = "${var.environment}.${var.zone_name}" #dev.daws84s.site
  type    = "A"

  alias {
    name                   = module.frontend_alb.dns_name
    zone_id                = module.frontend_alb.zone_id # This is the ZONE ID of ALB
    evaluate_target_health = true
  }
}
resource "aws_lb_target_group" "frontend" {
  name     = "${var.project}-${var.environment}-frontend" #roboshop-dev-catalogue
  port     = 8080
  protocol = "HTTP"
  vpc_id   = data.aws_ssm_parameter.vpc-id
  deregistration_delay = 120
  target_type = "ip"
  health_check {
    healthy_threshold = 2
    interval = 5
    matcher = "200-299"
    path = "/"
    port = 8080
    timeout = 2
    unhealthy_threshold = 3
  }
}

resource "aws_lb_listener_rule" "frontend" {
  listener_arn = aws_lb_listener.ingress_alb.arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend.arn
  }

  condition {
    host_header {
      values = ["${var.environment}.${var.zone_name}"] # https://dev.daws84s.site
    }
  }
}  