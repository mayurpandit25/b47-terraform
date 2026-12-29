resource "aws_instance" "ec2" {
    for_each = tomap({
        server-1 = "t3.micro"
        server-2 = "c7i-flex.large"
        server-3 = "m7i-flex.large"
    })
    ami = "ami-0d8b9c31ac1c908f3"
    instance_type = each.value 
    # count = 2 
    key_name = "rohit"
    tags = {
      Name = each.key
    } 
}

