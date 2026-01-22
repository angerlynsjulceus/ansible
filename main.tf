provider "aws" {
  region = "us-east-1"
}

# Get specific VPC and subnet
data "aws_vpc" "selected" {
  id = "vpc-023ff1ed7a7499554"
}

data "aws_subnet" "selected" {
  id = "subnet-0c9b2e6df4e3d1922"
}

# ===================================================================================
# 1. Get Latest Ubuntu AMI
# ===================================================================================
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical
  
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
  
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ===================================================================================
# 2. Create a Security Group (Replaces Step 1 manual SG)
# ===================================================================================
resource "aws_security_group" "ansible_sg" {
  name        = "ansible-sg"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = data.aws_vpc.selected.id

  tags = {
    Name = "ansible-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ansible_sg_ipv4" {
  security_group_id = aws_security_group.ansible_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "ansible_sg_ipv4_ssh" {
  security_group_id = aws_security_group.ansible_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.ansible_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" 
}

# ===================================================================================
# 3. Launch your Instances (Replaces Step 1 manual launch)
# ===================================================================================
resource "aws_instance" "master" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t2.micro"
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.ansible_sg.id]
  subnet_id                   = data.aws_subnet.selected.id
  associate_public_ip_address = true
  monitoring                  = true
  
  root_block_device {
    encrypted = true
  }
  
  tags = { Name = "Ansible-Master" }
}

resource "aws_instance" "nodes" {
  count                       = 2
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t2.micro"
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.ansible_sg.id]
  subnet_id                   = data.aws_subnet.selected.id
  associate_public_ip_address = true
  monitoring                  = true
  
  root_block_device {
    encrypted = true
  }
  
  tags = { Name = "Ansible-Node-${count.index}" }
}

resource "local_file" "ansible_inventory" {
  content = <<-EOT
[webservers]
%{for ip in aws_instance.nodes[*].public_ip~}
${ip}
%{endfor~}
EOT
  filename = "${path.module}/hosts"
}

