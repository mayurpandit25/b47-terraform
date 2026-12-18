## CREATE A VPC ##
resource "aws_vpc" "my_vpc" {
    cidr_block = "10.0.0.0/16"
    tags = {
      Name = "my_vpc"
    }
}

resource "aws_subnet" "public_subnet" {
    vpc_id = aws_vpc.my_vpc.id 
    cidr_block = "10.0.0.0/20"
    availability_zone = "us-west-2a"
    map_public_ip_on_launch = true
    tags = {
      Name = "public_subnet"
    }
}

resource "aws_subnet" "private_subnet" {
    vpc_id = aws_vpc.my_vpc.id
    cidr_block = "10.0.16.0/20"  
    availability_zone = "us-west-2b"
    tags = {
      Name = "private_subnet"
    }
}

resource "aws_internet_gateway" "IGW" {
    vpc_id = aws_vpc.my_vpc.id 
    tags = {
      Name = "IGW"
    }
}

resource "aws_eip" "nat_eip" {
    domain = "vpc"
    tags = {
        Name = "nat_eip"
    }
}

resource "aws_nat_gateway" "nat" {
    subnet_id = aws_subnet.public_subnet.id 
    allocation_id = aws_eip.nat_eip.id 
    tags = {
      Name = "nat"
    }
}

resource "aws_route_table" "public_rt" {
    vpc_id = aws_vpc.my_vpc.id 
    route {
        gateway_id = aws_internet_gateway.IGW.id 
        cidr_block = "0.0.0.0/0"
    }
    tags = {
      Name = "public_rt"
    } 
}

resource "aws_route_table_association" "public_rt_assoc" {
    subnet_id = aws_subnet.public_subnet.id 
    route_table_id = aws_route_table.public_rt.id 
}

resource "aws_route_table" "private_rt" {
    vpc_id = aws_vpc.my_vpc.id 
    route {
        nat_gateway_id = aws_nat_gateway.nat.id 
        cidr_block = "0.0.0.0/0"
    }
    tags = {
      Name = "private_rt"
    }
}

resource "aws_route_table_association" "private_rt_assoc" {
    subnet_id = aws_subnet.private_subnet.id 
    route_table_id = aws_route_table.private_rt.id 
}

## CREATE A SECURITY GROUP ##
resource "aws_security_group" "sg" {
    name = "my_security_group"
    description = "my_security_group"
    vpc_id = aws_vpc.my_vpc.id 

    ingress {
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress {
        from_port = 22
        to_port = 22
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
      Name = "my_security_group"
    }
}

## CREATE A PUBLIC AND PRIVATE INSTANCE ##
resource "aws_instance" "public_instance" {
    ami = "ami-0d8b9c31ac1c908f3"
    instance_type = "t3.micro"
    key_name = "rohit"
    subnet_id = aws_subnet.public_subnet.id 
    associate_public_ip_address = true 
    vpc_security_group_ids = [aws_security_group.sg.id]
    user_data = file("/root/b47-terraform/Day-4/user_data.sh")
    tags = {
      Name = "public_instance"
    } 
}

resource "aws_instance" "private_instance" {
    ami = "ami-0d8b9c31ac1c908f3"
    instance_type = "t3.micro"
    key_name = "rohit"
    subnet_id = aws_subnet.private_subnet.id 
    vpc_security_group_ids = [aws_security_group.sg.id]
    tags = {
      Name = "private_instance"
    } 
}





