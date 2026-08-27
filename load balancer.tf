resource "aws_lb" "external_alb" {
    name     = "ext-alb"
    internal = false
    load_balancer_type  = "application"
    security_groups    = [aws_security_group.alb_sg.id]
    subnets            = [aws_subnet.public_1.id, aws_subnet.public_2.id]

}

resource "aws_lb_target_group" "web_tg" {
    name  = "web-tg"
    port  = 80
    protocol = "HTTP"
    vpc_id  =  aws_vpc.myvpc.id
}

resource "aws_lb" "internal_alb" {
    name = "int-alb"
    internal = true
    load_balancer_type  = "application"
    security_groups = [aws_security_group.internal_alb_sg.id]
    subnets         = [aws_subnet.private_app_1.id, aws_subnet.private_app_2.id]
}

resource "aws_lb_target_group" "app_tg" {
     name = "app-tg"
     port = 8080
     protocol = "HTTP"
     vpc_id = aws_vpc.myvpc.id

}

resource "aws_lb_listener" "internal_http" {
    load_balancer_arn  = aws_lb.internal_alb.arn
    port               = "80"
    protocol           = "HTTP"
    default_action {
        type           = "forward"
        target_group_arn  = aws_lb_target_group.app_tg.arn
    }
}