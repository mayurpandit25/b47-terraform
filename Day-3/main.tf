data "aws_vpc" "default_vpc" {
    default = true
}

resource "aws_s3_bucket" "s3" {
    bucket = "mayur-s3-bucket123.com"
    tags = {
        Name = "mayur-s3-bucket123.com"
    }
}

resource "aws_security_group" "sg" {
    name = "my_security_group"
    description = "my_security_group"
    vpc_id = data.aws_vpc.default_vpc.id 

    ingress {
        from_port = 80 
        to_port   = 80 
        protocol  = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress {
        from_port = 22 
        to_port   = 22 
        protocol  = "tcp"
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

resource "aws_instance" "ec2" {
    ami = "ami-0d8b9c31ac1c908f3"
    instance_type = "c7i-flex.large"
    key_name = "rohit"
    vpc_security_group_ids = [aws_security_group.sg.id]
    user_data = file("/root/b47-terraform/Day-3/user_data.sh")
    depends_on = [aws_s3_bucket.s3]

    root_block_device {
        volume_size = 10
        volume_type = "gp3"
    }

    tags = {
        Name = "MyServer"
    }  
}

