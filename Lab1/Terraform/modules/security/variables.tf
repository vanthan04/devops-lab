variable "vpc_id" {
  description = "ID của VPC (Lấy từ module network truyền sang)"
  type        = string
}

variable "my_ip" {
  description = "IP cá nhân của bạn để cho phép SSH (VD: 1.2.3.4/32)"
  type        = string
  # Nếu bạn chưa biết IP mình, có thể để 0.0.0.0/0 để test, nhưng không an toàn
  default     = "0.0.0.0/0" 
}