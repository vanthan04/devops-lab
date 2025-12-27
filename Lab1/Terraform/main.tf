# --- 0. CẤU HÌNH TERRAFORM VÀ PROVIDER ---
terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "Lab"
      Project     = "NT548.Q11"
      ManagedBy   = "Terraform"
    }
  }
}

module "network" {
  source = "./modules/networking"

  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  availability_zone   = var.availability_zone
}

module "security" {
  source = "./modules/security"

  vpc_id = module.network.vpc_id

  my_ip = var.my_ip
}

module "compute" {
  source = "./modules/compute"

  public_subnet_id  = module.network.public_subnet_id
  private_subnet_id = module.network.private_subnet_id

  public_sg_id  = module.security.public_sg_id
  private_sg_id = module.security.private_sg_id
}
