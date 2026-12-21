#!/bin/bash
dnf update -y
dnf install httpd -y
systemctl start httpd.service
systemctl enable httpd.service
echo "<h1> Welcome to Terraform $HOSTNAME </h1>" > /var/www/html/index.html

