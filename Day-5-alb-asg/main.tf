## autoscaling with load balancer

##DEFAULT VPC
data "aws_vpc" "default" {
    default = true 
}

##DEFAULT SUBNETS
data "aws_subnets" "default" {
    filter {
      name = "vpc-id"
      values = [data.aws_vpc.default.id]
    }

    filter {
      name = "default-for-az"
      values = ["true"]
    }
}

##SECURITY GROUP
resource "aws_security_group" "alb_sg" {
    name = "alb_sg"
    description = "alb_sg"
    vpc_id = data.aws_vpc.default.id 

    ingress {
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "alb_sg"
    }
}

##TARGET GROUP
resource "aws_lb_target_group" "tg" {
    name = "tg"
    port = var.tg_port
    protocol = "HTTP"
    vpc_id = data.aws_vpc.default.id 
    health_check {
      path = "/"
    }
}

##APPLICATION LOAD BALANCER
resource "aws_lb" "alb" {
    name = var.lb_name
    internal = var.internal
    load_balancer_type = var.lb_type
    security_groups = [aws_security_group.alb_sg.id]
    subnets = data.aws_subnets.default.ids
}

##LISTENERS
resource "aws_lb_listener" "listener" {
    load_balancer_arn = aws_lb.alb.arn
    port = 80
    protocol = "HTTP"
    default_action {
      type = "forward"
      target_group_arn = aws_lb_target_group.tg.arn
    } 
}

##LAUNCH TEMPLATE
resource "aws_launch_template" "lt" {
    name_prefix = "web-template"
    image_id = var.ami
    instance_type = var.instance_type
    key_name = var.key_name
    vpc_security_group_ids = [aws_security_group.alb_sg.id]
    user_data = filebase64("/root/b47-terraform/Day-5-alb-asg/user_data.sh")
}

##AUTOSCALING GROUP
resource "aws_autoscaling_group" "asg" {
    name = "asg"
    launch_template {
      id = aws_launch_template.lt.id 
      version = "$Latest"
    }
    desired_capacity = var.desired
    min_size = var.min
    max_size = var.max
    vpc_zone_identifier = data.aws_subnets.default.ids
    target_group_arns = [aws_lb_target_group.tg.arn]
    health_check_type = "ELB"
}




