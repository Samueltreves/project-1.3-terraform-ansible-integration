resource "aws_vpc" "main" {
 cidr_block = var.vpc_cidr
 enable_dns_support = true
 enable_dns_hostnames = true

 tags = {
 Name = "var.projectname-{var.environment}-vpc"
 }
}

resource "aws_internet_gateway" "igw" {
 vpc_id = aws_vpc.main.id

 tags = {
 Name = "var.projectname-{var.environment}-igw"
 }
}

resource "aws_subnet" "public" {
 vpc_id = aws_vpc.main.id
 cidr_block = cidrsubnet(var.vpc_cidr, 8, 1)
 map_public_ip_on_launch = true

 tags = {
 Name = "var.projectname-{var.environment}-public-subnet"
 Tier = "public"
 }
}

resource "aws_subnet" "private" {
 vpc_id = aws_vpc.main.id
 cidr_block = cidrsubnet(var.vpc_cidr, 8, 2)
 map_public_ip_on_launch = false

 tags = {
 Name = "var.projectname-{var.environment}-private-subnet"
 Tier = "private"
 }
}

resource "aws_security_group" "webserver_sg" {
 name = "var.projectname-{var.environment}-webserver-sg"
 description = "Zero-Trust SG for webservers (No inbound SSH)"
 vpc_id = aws_vpc.main.id

 ingress {
 description = "Allow HTTP traffic"
 from_port = 80
 to_port = 80
 protocol = "tcp"
 cidr_blocks = ["0.0.0.0/0"]
 }

 egress {
 description = "Allow all outbound traffic for SSM and updates"
 from_port = 0
 to_port = 0
 protocol = "-1"
 cidr_blocks = ["0.0.0.0/0"]
 }

 tags = {
 Name = "var.projectname-{var.environment}-webserver-sg"
 Role = "webserver"
 }
}
