provider "aws" {
    region = "us-east-1"
}

# 3. Using list of objects for subnet and vpc cidr block
variable "cidr_blocks" {
    description = "cidr block for vpc and subnets"
    #default = "10.0.20.0/24"
    #type = string
    type = list(object({
        cidr_block = string
        name = string
    }))
}

# variable "environment" {
#     description = "deployment environment"
# }

resource "aws_vpc" "development-vpc" {
    cidr_block =  var.cidr_blocks[0].cidr_block #"10.0.0.0/16"
    tags = {
        Name: var.cidr_blocks[0].name
    }
}

resource "aws_subnet" "dev-subnet-1" {
    vpc_id     = aws_vpc.development-vpc.id
    cidr_block = var.cidr_blocks[1].cidr_block #10.0.10.0/24
    availability_zone = "us-east-1a"
    tags = {
        Name: var.cidr_blocks[1].name
    }
}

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

data "aws_vpc" "existing_vpc" {
    default = true
}

# resource "aws_subnet" "dev-subnet-2" {
#     vpc_id     = data.aws_vpc.existing_vpc.id
#     cidr_block = "172.31.80.0/20"
#     availability_zone = "us-east-1a"
#}

output "dev-vpc-id" {
  value       = aws_vpc.development-vpc.id
}


output "dev-subnet-id" {
  value       = aws_subnet.dev-subnet-1.id
}
