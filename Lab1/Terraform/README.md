# Lab 1: AWS Infrastructure với Terraform

## 📋 Mô tả
Dự án này sử dụng Terraform để tự động triển khai một hạ tầng AWS hoàn chỉnh bao gồm:
- VPC với Public và Private Subnets
- Internet Gateway và NAT Gateway
- Security Groups với cấu hình bảo mật
- 2 EC2 instances (Public Bastion Host và Private Server)
- SSH Key Pair tự động sinh

## 🏗️ Kiến trúc

```
┌─────────────────────────────────────────────────────────┐
│                       VPC (10.0.0.0/16)                 │
│                                                         │
│  ┌──────────────────────┐    ┌──────────────────────┐  │
│  │  Public Subnet       │    │  Private Subnet      │  │
│  │  (10.0.1.0/24)       │    │  (10.0.2.0/24)       │  │
│  │                      │    │                      │  │
│  │  ┌──────────────┐    │    │  ┌──────────────┐   │  │
│  │  │ Public EC2   │    │    │  │ Private EC2  │   │  │
│  │  │ (Bastion)    │────┼────┼──│ (Database)   │   │  │
│  │  │ SSH + HTTP   │    │    │  │ SSH via      │   │  │
│  │  └──────────────┘    │    │  │ Bastion      │   │  │
│  │         │             │    │  └──────────────┘   │  │
│  │         │             │    │         │           │  │
│  └─────────┼─────────────┘    └─────────┼───────────┘  │
│            │                            │              │
│     ┌──────▼─────┐              ┌───────▼────────┐    │
│     │  Internet  │              │  NAT Gateway   │    │
│     │  Gateway   │              │  (Elastic IP)  │    │
│     └────────────┘              └────────────────┘    │
└─────────────────────────────────────────────────────────┘
                    │
                Internet
```

## 📁 Cấu trúc thư mục

```
Terraform/
├── main.tf                 # File chính gọi các modules
├── variables.tf            # Khai báo biến
├── outputs.tf              # Output sau khi deploy
├── terraform.tfvars        # Giá trị biến (CẤU HÌNH TẠI ĐÂY)
└── modules/
    ├── networking/         # Module mạng (VPC, Subnets, IGW, NAT)
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── security/           # Module bảo mật (Security Groups)
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── compute/            # Module máy chủ (EC2 instances)
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

## 🚀 Hướng dẫn sử dụng

### Yêu cầu
- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- AWS CLI đã cấu hình
- AWS Account với quyền tạo VPC, EC2, Security Groups

### Bước 1: Cấu hình AWS Credentials

```bash
# Cách 1: Sử dụng AWS CLI
aws configure

# Cách 2: Thiết lập biến môi trường
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="ap-southeast-1"
```

### Bước 2: Chỉnh sửa cấu hình

Mở file `terraform.tfvars` và thay đổi các giá trị:

```hcl
# Cấu hình vùng
aws_region        = "ap-southeast-1"        # Thay đổi vùng nếu cần
availability_zone = "ap-southeast-1a"

# Cấu hình mạng
vpc_cidr            = "10.0.0.0/16"
public_subnet_cidr  = "10.0.1.0/24"
private_subnet_cidr = "10.0.2.0/24"

# Cấu hình IP cá nhân (QUAN TRỌNG!)
my_ip = "your.public.ip/32"  # Thay bằng IP của bạn hoặc "0.0.0.0/0" để test
```

**⚠️ LƯU Ý**: Để tìm IP của bạn, truy cập: https://whatismyipaddress.com/

### Bước 3: Triển khai

```bash
# 1. Khởi tạo Terraform (tải providers và modules)
terraform init

# 2. Xem trước những gì sẽ được tạo
terraform plan

# 3. Triển khai hạ tầng
terraform apply

# Terraform sẽ hỏi xác nhận, gõ: yes
```

### Bước 4: Kết nối SSH

Sau khi deploy xong, Terraform sẽ hiển thị IP của các servers:

```bash
# Kết nối vào Public Server (Bastion)
ssh -i lab-key.pem ubuntu@<PUBLIC_SERVER_IP>

# Từ Public Server, kết nối vào Private Server
ssh -i lab-key.pem ubuntu@<PRIVATE_SERVER_IP>
```

**Lưu ý**: File `lab-key.pem` được tự động tạo trong thư mục Terraform.

### Bước 5: Xóa hạ tầng (khi không dùng nữa)

```bash
# Xóa toàn bộ resources để tránh tốn phí
terraform destroy

# Xác nhận: yes
```

## 📦 Resources được tạo

| Resource Type | Name | Description |
|--------------|------|-------------|
| VPC | lab-vpc | Virtual Private Cloud (10.0.0.0/16) |
| Subnet | lab-public-subnet | Public Subnet (10.0.1.0/24) |
| Subnet | lab-private-subnet | Private Subnet (10.0.2.0/24) |
| Internet Gateway | lab-igw | Cổng kết nối Internet cho Public Subnet |
| NAT Gateway | lab-nat-gw | NAT cho Private Subnet ra Internet |
| Elastic IP | - | IP tĩnh cho NAT Gateway |
| Security Group | lab-public-sg | Cho phép SSH (port 22) và HTTP (port 80) |
| Security Group | lab-private-sg | Chỉ cho phép SSH từ Public SG |
| Security Group | lab-default-sg | Default SG cho VPC |
| EC2 Instance | Lab-Public-Server | Ubuntu 22.04 (t2.micro) trong Public Subnet |
| EC2 Instance | Lab-Private-Server | Ubuntu 22.04 (t2.micro) trong Private Subnet |
| Key Pair | lab-key-pair | SSH key tự động sinh |

## 🔒 Cấu hình Security

### Public Security Group
- **Ingress**:
  - SSH (22): Chỉ từ IP của bạn
  - HTTP (80): Từ Internet (0.0.0.0/0)
- **Egress**: Tất cả traffic

### Private Security Group
- **Ingress**:
  - SSH (22): Chỉ từ máy có Public SG (Security Group Chaining)
- **Egress**: Tất cả traffic (qua NAT Gateway)

## 🎯 Outputs

Sau khi deploy, Terraform sẽ hiển thị:

```
Outputs:

public_server_ip = "x.x.x.x"      # IP để SSH vào
private_server_ip = "10.0.2.x"     # IP nội bộ
```

## 📝 Modules

### 1. Networking Module
- Tạo VPC, Subnets, Internet Gateway, NAT Gateway
- Cấu hình Route Tables

### 2. Security Module
- Tạo Security Groups cho Public và Private servers
- Implement Security Group Chaining

### 3. Compute Module
- Tự động tìm AMI Ubuntu mới nhất
- Tạo SSH Key Pair tự động
- Deploy EC2 instances

## ⚙️ Customization

### Thay đổi loại EC2 instance

Sửa trong `modules/compute/main.tf`:

```hcl
resource "aws_instance" "public_server" {
  instance_type = "t2.small"  # Thay vì t2.micro
  # ...
}
```

### Thêm region mới

Sửa trong `terraform.tfvars`:

```hcl
aws_region = "us-east-1"
availability_zone = "us-east-1a"
```

## 🐛 Troubleshooting

### Lỗi: "Error launching source instance: InvalidKeyPair.NotFound"
- Chạy `terraform destroy` rồi `terraform apply` lại

### Lỗi: "Permission denied (publickey)"
- Kiểm tra quyền file key: `chmod 400 lab-key.pem`
- Đảm bảo đang dùng user `ubuntu`

### Không SSH được vào Public Server
- Kiểm tra `my_ip` trong `terraform.tfvars` có đúng không
- Kiểm tra Security Group có mở port 22 không

### NAT Gateway tốn phí
- NAT Gateway tính phí theo giờ (~$0.045/hour)
- Nhớ chạy `terraform destroy` khi không dùng

## 💰 Chi phí ước tính

| Resource | Giá/tháng (ap-southeast-1) |
|----------|---------------------------|
| EC2 t2.micro x2 | ~$17 (Free tier: $0) |
| NAT Gateway | ~$32 |
| Elastic IP (unused) | ~$3.6 |
| Data transfer | Varies |

**Tổng ước tính**: ~$52/tháng (không bao gồm Free Tier)

## 📚 Tài liệu tham khảo

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS VPC Documentation](https://docs.aws.amazon.com/vpc/)
- [Terraform Modules](https://www.terraform.io/docs/language/modules/index.html)

## 👤 Tác giả

NT548.Q11 - Lab 1

## 📄 License

This project is for educational purposes.

---

**⚠️ CHÚ Ý**: Luôn chạy `terraform destroy` sau khi hoàn thành lab để tránh phát sinh chi phí không mong muốn!