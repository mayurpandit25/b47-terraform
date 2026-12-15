resource "aws_instance" "ec2" {
    ami = "ami-0a2eca9ccbfc264a8"
    instance_type = "t3.micro"
    key_name = "rohit"
    vpc_security_group_ids = ["sg-06e0fe19eeee38596"]
    tags = {
        Name = "my_server"
    }
}


