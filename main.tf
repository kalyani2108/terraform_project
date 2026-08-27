resource "aws_vpc" "myvpc" {
    cidr_block = "10.10.0.0/16"
    enable_dns_support = true
    enable_dns_hostnames = true

    tags = {
        Name = "MyVPC"
    }
}
resource "aws_internet_gateway" "myigw" {
    vpc_id = aws_vpc.myvpc.id

    tags = {
        Name = "MyInternetGateway"
    }

}
resource "aws_subnet" "public_1" {
    vpc_id = aws_vpc.myvpc.id
    cidr_block = "10.10.1.0/24"
    availability_zone = "us-east-1a"
    map_public_ip_on_launch = true

    tags = {
        Name = "public-subnet-az1"
    }

}
resource "aws_subnet" "public_2" {
    vpc_id = aws_vpc.myvpc.id
    cidr_block = "10.10.2.0/24"
    availability_zone = "us-east-1b"
    map_public_ip_on_launch = true

    tags = {
        Name = "public-subnet-az2"
    }
}

    resource "aws_subnet" "private_app_1" {
        vpc_id = aws_vpc.myvpc.id
        cidr_block = "10.10.30.0/24"
        availability_zone = "us-east-1a"

        tags = {
            Name = "private-app-subnet-az1"
        }
    }

    resource "aws_subnet" "private_app_2" {
        vpc_id = aws_vpc.myvpc.id
        cidr_block = "10.10.40.0/24"
        availability_zone = "us-east-1b"

        tags = {
            Name = "private-app-subnet-az2"
        }
    }
    resource "aws_subnet" "private_db_1" {
        vpc_id = aws_vpc.myvpc.id
        cidr_block = "10.10.5.0/24"
        availability_zone = "us-east-1a"

        tags = {
            Name = "private-db-subnet-az1"
        }
    }
    resource "aws_subnet" "private_db_2" {
        vpc_id = aws_vpc.myvpc.id
        cidr_block = "10.10.6.0/24"
        availability_zone = "us-east-1b"

        tags = {
            Name = "private-db-subnet-az2"
        }
    }

resource "aws_eip" "nat_eip_az1" {
    domain = "vpc"

    tags = {
        Name = "nat_eip_az1"
    }

}
resource "aws_eip" "nat_eip_az2" {
    domain = "vpc"

    tags = {
        Name = "nat_eip_az2"
    }
}

resource "aws_nat_gateway" "nat_gw_az1" {
    allocation_id = aws_eip.nat_eip_az1.id
    subnet_id = aws_subnet.public_1.id

    tags = {
        Name = "nat_gw_az1"
    }
    depends_on = [
        aws_internet_gateway.myigw
    ]
}
resource "aws_nat_gateway" "nat_az2" {
    allocation_id = aws_eip.nat_eip_az2.id
    subnet_id = aws_subnet.public_2.id

    tags = {
        Name = "nat_gw_az2"
    }

    depends_on = [
        aws_internet_gateway.myigw
    ]


}

resource "aws_route_table" "MRT" {
    vpc_id = aws_vpc.myvpc.id

    tags = {
        Name = "main-route-table"
    }
} 
resource "aws_route" "public_internet_access" {
    route_table_id         = aws_route_table.MRT.id
    destination_cidr_block = "0.0.0.0/0"
    gateway_id             = aws_internet_gateway.myigw.id
} 

resource "aws_route_table" "CRT_1" {
    vpc_id = aws_vpc.myvpc.id

    tags = {
        Name = "private-route-table-1"
    }

}

resource "aws_route" "private_nat_1" {
    route_table_id          = aws_route_table.CRT_1.id
    destination_cidr_block  = "0.0.0.0/0"
    nat_gateway_id          = aws_nat_gateway.nat_gw_az1.id
}

resource "aws_route_table" "CRT_2" {
    vpc_id    = aws_vpc.myvpc.id

    tags = {
        Name = "private-route-table-1"
    }
}

resource "aws_route" "private_nat_2" {
    route_table_id         = aws_route_table.CRT_2.id
    destination_cidr_block = "0.0.0.0/0"
    nat_gateway_id         = aws_nat_gateway.nat_az2.id
} 

resource "aws_route_table_association" "public_1" {
    subnet_id  = aws_subnet.public_1.id
    route_table_id   = aws_route_table.MRT.id
}

resource "aws_route_table_association" "public_2" {
    subnet_id = aws_subnet.public_2.id
    route_table_id = aws_route_table.MRT.id
}

resource "aws_route_table_association" "private_app1" {
    subnet_id = aws_subnet.private_app_1.id
    route_table_id = aws_route_table.CRT_1.id
} 

resource "aws_route_table_association" "private_app2" {
    subnet_id = aws_subnet.private_app_2.id
    route_table_id = aws_route_table.CRT_2.id
}