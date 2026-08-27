resource "aws_db_subnet_group" "rds" {
    name    = "rds-subnet-group"
    subnet_ids  =  [aws_subnet.private_db_1.id, aws_subnet.private_db_2.id]
}

resource "aws_db_instance" "postgresql" {
    allocated_storage  = 20
    engine             = "postgres"
    db_name            = "mydb"
    engine_version     =  "15"
    instance_class     = "db.t3.micro"
    username           = "dbuser"
    password           = "kalyani2108"
    db_subnet_group_name = aws_db_subnet_group.rds.name
    vpc_security_group_ids = [aws_security_group.db_sg.id]
    skip_final_snapshot    = true
}
