# ======= Start of c10-02-ALB-application-loadbalancer.tf =======

# ------------------------------------------------------------------
# Security Group for the Application Load Balancer
# ------------------------------------------------------------------
module "loadbalancer_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.1.0"

  name        = "${local.name}-alb-sg"
  description = "Allow inbound HTTP and HTTPS for ALB"
  vpc_id      = module.vpc.vpc_id

  # Allow incoming HTTP (80) and HTTPS (443)
  ingress_with_cidr_blocks = [
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = "0.0.0.0/0"
      description = "Allow HTTP traffic"
    },
    {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = "0.0.0.0/0"
      description = "Allow HTTPS traffic"
    }
  ]

  # Allow all outbound traffic
  egress_rules = ["all-all"]

  tags = local.common_tags
}

# ------------------------------------------------------------------
# Application Load Balancer (ALB)
# ------------------------------------------------------------------
module "alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "5.16.0"

  name                = "${local.name}-alb"
  load_balancer_type  = "application"
  vpc_id              = module.vpc.vpc_id
  subnets             = [
    module.vpc.public_subnets[0],
    module.vpc.public_subnets[1]
  ]
#  security_groups     = [module.loadbalancer_sg.this_security_group_id]
security_groups = [module.loadbalancer_sg.security_group_id]

  # ----------------------------------------------------------------
  # HTTP Listener (redirects HTTP to HTTPS)
  # ----------------------------------------------------------------
  http_tcp_listeners = [
    {
      port         = 80
      protocol     = "HTTP"
      action_type  = "redirect"
      redirect = {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  ]

  # ----------------------------------------------------------------
  # Target Groups
  # ----------------------------------------------------------------
  target_groups = [
    # App1 Target Group - TG Index = 0
    {
      name_prefix          = "app1-"
      backend_protocol     = "HTTP"
      backend_port         = 80
      target_type          = "instance"
      deregistration_delay = 10
      health_check = {
        enabled             = true
        interval            = 30
        path                = "/app1/index.html"
        port                = "traffic-port"
        healthy_threshold   = 3
        unhealthy_threshold = 3
        timeout             = 6
        protocol            = "HTTP"
        matcher             = "200-399"
      }
      protocol_version = "HTTP1"

      # App1 Targets
      targets = {
        my_app1_vm1 = {
          target_id = module.ec2_private_app1.id[0]
          port      = 80
        },
        my_app1_vm2 = {
          target_id = module.ec2_private_app1.id[1]
          port      = 80
        }
      }

      tags = local.common_tags
    },

    # App2 Target Group - TG Index = 1
    {
      name_prefix          = "app2-"
      backend_protocol     = "HTTP"
      backend_port         = 80
      target_type          = "instance"
      deregistration_delay = 10
      health_check = {
        enabled             = true
        interval            = 30
        path                = "/app2/index.html"
        port                = "traffic-port"
        healthy_threshold   = 3
        unhealthy_threshold = 3
        timeout             = 6
        protocol            = "HTTP"
        matcher             = "200-399"
      }
      protocol_version = "HTTP1"

      # App2 Targets
      targets = {
        my_app2_vm1 = {
          target_id = module.ec2_private_app2.id[0]
          port      = 80
        },
        my_app2_vm2 = {
          target_id = module.ec2_private_app2.id[1]
          port      = 80
        }
      }

      tags = local.common_tags
    }
  ]

  # ----------------------------------------------------------------
  # HTTPS Listener
  # ----------------------------------------------------------------
  https_listeners = [
    {
      port            = 443
      protocol        = "HTTPS"
      certificate_arn = module.acm.this_acm_certificate_arn
      action_type     = "fixed-response"
      fixed_response = {
        content_type = "text/plain"
        message_body = "Fixed Static message - for Root Context"
        status_code  = "200"
      }
    }
  ]

  # ----------------------------------------------------------------
  # HTTPS Listener Rules
  # ----------------------------------------------------------------
  https_listener_rules = [
    # Rule 1: /app1* → App1 target group
    {
      https_listener_index = 0
      actions = [
        {
          type               = "forward"
          target_group_index = 0
        }
      ]
      conditions = [{
        path_patterns = ["/app1*"]
      }]
    },
    # Rule 2: /app2* → App2 target group
    {
      https_listener_index = 0
      actions = [
        {
          type               = "forward"
          target_group_index = 1
        }
      ]
      conditions = [{
        path_patterns = ["/app2*"]
      }]
    }
  ]

  tags = local.common_tags
}

# ======= End of c10-02-ALB-application-loadbalancer.tf =======
