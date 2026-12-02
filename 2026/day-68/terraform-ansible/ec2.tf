# Key Value pair
resource "aws_key_pair" "terra-key" {
  key_name   = "terra-automate-key"
  public_key = file("terra-automate-key.pub")
}

# VPC
resource "aws_default_vpc" "default" {
  tags = {
    Name = "Default VPC"
  }
}

# Security Group
resource "aws_security_group" "terra-sec-grp" {
  name        = "terra-sec-grp"
  description = " This is inbound and outbound rule for Allow all traffic "
  vpc_id      = aws_default_vpc.default.id # interpolation
}

# Inbound for http port rules for NGINX
resource "aws_vpc_security_group_ingress_rule" "allow_http" {
  security_group_id = aws_security_group.terra-sec-grp.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

# Inbound for ssh port 22
resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {
  security_group_id = aws_security_group.terra-sec-grp.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

# Outbound for all traffic
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic" {
  security_group_id = aws_security_group.terra-sec-grp.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}


# EC2 instance create
resource "aws_instance" "demo_inst" {

  for_each = var.instances # Iterate through each instance and give its ami value
  ami      = each.value.ami

  instance_type = each.value.instance_type # instance type

  key_name = aws_key_pair.terra-key.key_name # key pair

  vpc_security_group_ids = [aws_security_group.terra-sec-grp.id] # VPC ans security group

  # disk storage (EBS) root Storage
  root_block_device {
    volume_size = 10
    volume_type = "gp3"
  }

  # Instance Name
  tags = {
    Name     = each.key
    OsFamily = each.value.os_family

  }
}