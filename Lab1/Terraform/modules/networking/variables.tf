variable "vpc_cidr" {
  description = "Dải IP cho toàn bộ VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "Dải IP cho Public Subnet"
  type        = string
}

variable "private_subnet_cidr" {
  description = "Dải IP cho Private Subnet"
  type        = string
}

variable "availability_zone" {
  description = "Availability Zone để đặt Subnet (VD: ap-southeast-1a)"
  type        = string
}