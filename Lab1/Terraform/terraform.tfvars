# Cấu hình vùng
aws_region        = "us-east-1"
availability_zone = "us-east-1a"

# Cấu hình mạng
vpc_cidr            = "10.0.0.0/16"
public_subnet_cidr  = "10.0.1.0/24"
private_subnet_cidr = "10.0.2.0/24"

# Cấu hình IP cá nhân (Thay bằng IP của bạn hoặc để 0.0.0.0/0 để test nhanh)
my_ip = "0.0.0.0/0"