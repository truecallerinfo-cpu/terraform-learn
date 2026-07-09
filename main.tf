
provider "aws" {
    region = "us-east-1"
}

variable "vpc_cidr_block" {}
variable "subnet_cidr_block" {}
variable "avail_zone" {}
variable "env_prefix" {}
variable "my_ip" {}
variable "instance_type" {}
variable "my_public_key" {}
variable "public_key_location" {}
variable "private_key_location" {}

resource "aws_vpc" "myapp-vpc" {
  cidr_block = var.vpc_cidr_block
  tags = {
    Name: "${var.env_prefix}-vpc"
  }
}

resource "aws_subnet" "myapp-subnet-1" {
    vpc_id = aws_vpc.myapp-vpc.id
    cidr_block = var.subnet_cidr_block
    availability_zone = var.avail_zone
    tags = {
      Name: "${var.env_prefix}-subnet"
    }
}

# for creating new routing table
resource "aws_route_table" "myapp-route-table" {
  vpc_id = aws_vpc.myapp-vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myapp-igw.id
  }
  tags = {
    Name: "${var.env_prefix}-rtb"
  }
}

resource "aws_internet_gateway" "myapp-igw" {
  vpc_id = aws_vpc.myapp-vpc.id
  tags = {
    Name: "${var.env_prefix}-igw"
  }
}

# routing table association on newly created rtb
resource "aws_route_table_association" "a-rtb-subnet" {
  subnet_id = aws_subnet.myapp-subnet-1.id
  route_table_id = aws_route_table.myapp-route-table.id
}

resource "aws_security_group" "myapp-sg" {
  name = "myapp-sg"
  vpc_id = aws_vpc.myapp-vpc.id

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
      values = ["al2023-ami-*-x86_64"]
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
  subnet_id = aws_subnet.myapp-subnet-1.id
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
  
  #user_data = file("entry_script.sh")
  user_data_replace_on_change = true

  connection {
    type = "ssh"
    host = self.public_ip
    user = "ec2-user"
    private_key = file(var.private_key_location)
  }

#   provisioner "file" {
#     source = "entry_script.sh"
#     destination = "/home/ec2-user/entry_script.sh"
#   }

  provisioner "remote-exec" {
    #inline = ["/home/ec2-user/entry_script.sh"] 
    script = "entry_script.sh"
  }

  provisioner "local-exec" {
    command = "echo ${self.public_ip}"
  }

  tags = {
    Name: "${var.env_prefix}-server"
  }
}

output "aws_ami_id" {
    value = data.aws_ami.latest-amazon-linux-image.id    
}

output "ec2_public_ip" {
    value = aws_instance.myapp-server.public_ip
}

# # add to default routing table if new rtb is not required
# resource "aws_default_route_table" "main-rtb" {
#   default_route_table_id = aws_vpc.myapp-vpc.default_route_table_id
#   route {
#     cidr_block = "0.0.0.0/0"
#     gateway_id = aws_internet_gateway.myapp-igw.id
#   }
#   tags = {
#     Name: "${var.env_prefix}-rtb"
#   }
# }

###########
# version 1
# provider "aws" {
#     region = "us-east-1"
# }

# # 3. Using list of objects for subnet and vpc cidr block
# variable "cidr_blocks" {
#     description = "cidr block for vpc and subnets"
#     #default = "10.0.20.0/24"
#     #type = string
#     type = list(object({
#         cidr_block = string
#         name = string
#     }))
# }

# # variable "environment" {
# #     description = "deployment environment"
# # }

# resource "aws_vpc" "development-vpc" {
#     cidr_block =  var.cidr_blocks[0].cidr_block #"10.0.0.0/16"
#     tags = {
#         Name: var.cidr_blocks[0].name
#     }
# }

# resource "aws_subnet" "dev-subnet-1" {
#     vpc_id     = aws_vpc.development-vpc.id
#     cidr_block = var.cidr_blocks[1].cidr_block #10.0.10.0/24
#     availability_zone = "us-east-1a"
#     tags = {
#         Name: var.cidr_blocks[1].name
#     }
# }

# # 2. Using list for subnet and vpc cidr block
# variable "cidr_block" {
#     description = "cidr block"
#     #default = "10.0.20.0/24"
#     #type = string
#     type = list(string)
# }

# variable "environment" {
#     description = "deployment environment"
# }

# resource "aws_vpc" "development-vpc" {
#     cidr_block =  var.cidr_block[0] #"10.0.0.0/16"
#     tags = {
#         Name: var.environment
#     }
# }

# resource "aws_subnet" "dev-subnet-1" {
#     vpc_id     = aws_vpc.development-vpc.id
#     cidr_block = var.cidr_block[1] #10.0.10.0/24
#     availability_zone = "us-east-1a"
#     tags = {
#         Name: "subnet-1-dev"
#     }
# }

# 1. with different subnet and vpc cidr block
# variable "subnet_cidr_block" {
#     description = "subnet cidr block"
#     #default = "10.0.20.0/24"
#     #type = string
#     type = list(string)
# }

# variable "vpc_cidr_block" {
#     description = "vpc cidr block"
# }

# variable "environment" {
#     description = "deployment environment"
#}#
# resource "aws_vpc" "development-vpc" {
#     cidr_block =  var.subnet_cidr_block #"10.0.0.0/16"
#     tags = {
#         Name: var.environment
#     }
# }

# resource "aws_subnet" "dev-subnet-1" {
#     vpc_id     = aws_vpc.development-vpc.id
#     cidr_block = var.subnet_cidr_block #10.0.10.0/24
#     availability_zone = "us-east-1a"
#     tags = {
#         Name: "subnet-1-dev"
#     }
# }

# data "aws_vpc" "existing_vpc" {
#     default = true
# }

# resource "aws_subnet" "dev-subnet-2" {
#     vpc_id     = data.aws_vpc.existing_vpc.id
#     cidr_block = "172.31.80.0/20"
#     availability_zone = "us-east-1a"
#}

# output "dev-vpc-id" {
#   value       = aws_vpc.development-vpc.id
# }


# output "dev-subnet-id" {
#   value       = aws_subnet.dev-subnet-1.id
# }
