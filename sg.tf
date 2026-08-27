resource "aws_security_group" "alb_sg" {
    name = "alb_sg"
    description = "Security group for ALB"
    vpc_id = aws_vpc.myvpc.id

    ingress {
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]

    }

    egress {
    description = "Allow all outbound traffic"
    from_port = 0
    to_port = 0
    protocol = "1"
    cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
    Name = "alb_sg"
     }  
}
    



resource "aws_security_group" "web_sg" {
    name = "web_sg"
    description = "Security group for web servers"
    vpc_id = aws_vpc.myvpc.id

    ingress {
        description = "Allow HTTP from ALB"
        from_port = 80
        to_port = 80
        protocol = "tcp"
        security_groups = [aws_security_group.alb_sg.id]

    }

    egress {
    description = "Allow all outbound traffic"
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    }

     tags = {
      Name = "web_sg"
     }
}


resource "aws_security_group" "internal_alb_sg" {
    name = "internal_alb_sg"
    description = "Security group for internal ALB"
    vpc_id = aws_vpc.myvpc.id

    ingress {
        description = "Allow HTTP from web servers"
        from_port = 80
        to_port = 80
        protocol = "tcp"
        security_groups = [aws_security_group.web_sg.id]
    }

    egress {
        description = "Allow all outbound traffic"
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "internal_alb_sg"
    }
}

resource "aws_security_group" "app_sg" {
    name = "app_server_sg"
    description = "Security group for app servers"
    vpc_id = aws_vpc.myvpc.id

    ingress {
        description = "Allow HTTP from internal ALB"
        from_port = 8080
        to_port = 8080
        protocol = "tcp"
        security_groups = [aws_security_group.internal_alb_sg.id]

    }
    egress {
        description = "Allow all outbound traffic"
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
    tags = {
        Name = "app_server_sg"
    }
}

resource "aws_security_group" "db_sg" {
    name = "db_sg"
    description = "Security group for DB"
    vpc_id = aws_vpc.myvpc.id

    ingress {
        description = "Allow MySQL from app servers"
        from_port = 3306
        to_port = 3306
        protocol = "tcp"
        security_groups = [aws_security_group.app_sg.id]
    }

    egress {
        description = "Allow all outbound traffic"
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]

    }
    tags = {
        Name = "rds_sg"
    }
}
