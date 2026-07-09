resource "aws_security_group" "myapp-sg" {
  name = "myapp-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port = 22
    to_port = 22
    protocol = "TCP"
    cidr_blocks = [var.my_ip]
  }
  ingress {
    from_port = 8080
    to_port = 8080
    protocol = "TCP"
    cidr_blocks = [var.my_ip]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    prefix_list_ids = []
  }

  tags = {
    Name: "${var.env_prefix}-sg"
  }
}

data "aws_ami" "latest-amazon-linux-image" {
    most_recent = true
    owners = ["amazon"]
    filter {
      name = "name"
      values = [var.image_name]
      #values = ["al2023-ami-*-x86_64"]
    }
    filter {
        name = "virtualization-type"
        values = ["hvm"]
    }
}

resource "aws_key_pair" "ssh-key" {
    key_name = "terraform-server-key"
    #public_key = var.my_public_key
    public_key = file(var.public_key_location)
  
}
resource "aws_instance" "myapp-server" {
  ami = data.aws_ami.latest-amazon-linux-image.id
  instance_type = var.instance_type

  subnet_id = var.subnet_id
  vpc_security_group_ids = [aws_security_group.myapp-sg.id]
  availability_zone = var.avail_zone

  associate_public_ip_address = true
  key_name = aws_key_pair.ssh-key.key_name

#   user_data = <<EOF
#                 #!/bin/bash
#                 sudo yum update -y && yum install -y docker
#                 sudo systemctl start docker
#                 sudo usermod -aG docker ec2-user
#                 until docker info >/dev/null 2>&1; do
#                 sleep 2
#                 done
#                 docker run -d --name nginx --restart unless-stopped -p 8080:80 nginx 
#             EOF
  
  user_data = file("entry_script.sh")

  user_data_replace_on_change = true
  tags = {
    Name: "${var.env_prefix}-server"
  }
}