variable "public_subnet_id" {
  description = "ID của Public Subnet (Lấy từ Networking)"
  type        = string
}

variable "private_subnet_id" {
  description = "ID của Private Subnet (Lấy từ Networking)"
  type        = string
}

variable "public_sg_id" {
  description = "ID của Public Security Group (Lấy từ Security)"
  type        = string
}

variable "private_sg_id" {
  description = "ID của Private Security Group (Lấy từ Security)"
  type        = string
}