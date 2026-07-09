
provider "aws" {
    region = "us-east-1"
}

resource "aws_vpc" "myapp-vpc" {
  cidr_block = var.vpc_cidr_block
  tags = {
    Name: "${var.env_prefix}-vpc"
  }
}

module "myapp-subnet" {
  source = "./modules/subnet"
  env_prefix = var.env_prefix
  vpc_id = aws_vpc.myapp-vpc.id
  avail_zone = var.avail_zone
  subnet_cidr_block = var.subnet_cidr_block
}

module "myapp-server" {
  source = "./modules/webserver"
  vpc_id = aws_vpc.myapp-vpc.id
  my_ip = var.my_ip
  env_prefix = var.env_prefix
  image_name =  var.image_name
  public_key_location = var.public_key_location
  instance_type = var.instance_type
  subnet_id = module.myapp-subnet.subnet.id
  avail_zone = var.avail_zone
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
