terraform {
  backend "s3" {
    bucket = "swen-terraform-rds-activity"
    key    = "wordpress-rds/terraform.tfstate"  # Different path
    region = "us-east-1"
  }
}


provider "aws" {
  region = var.region
}

# Module 1: VPC
module "vpc" {
  source = "./modules/vpc"
}

# Module 2: Subnets
module "subnets" {
  source = "./modules/subnets"
  vpc_id = module.vpc.vpc_id
}

# Module 3: Networking (IGW & Route Tables)
module "networking" {
  source           = "./modules/networking"
  vpc_id           = module.vpc.vpc_id
  public_subnet_id = module.subnets.public_subnet_id
}

# Module 4: Security Groups
module "security_groups" {
  source = "./modules/security_groups"
  vpc_id = module.vpc.vpc_id
}

# Module 5: RDS
module "rds" {
  source            = "./modules/rds"
  db_name           = var.db_name
  db_username       = var.db_username
  db_password       = var.db_password
  rds_sg_id         = module.security_groups.rds_sg_id
  private_subnet_id = module.subnets.private_subnet_id
  public_subnet_id  = module.subnets.public_subnet_id
}

# Module 6: EC2
module "ec2" {
  source           = "./modules/ec2"
  key_name         = var.key_name
  ec2_sg_id        = module.security_groups.ec2_sg_id
  public_subnet_id = module.subnets.public_subnet_id
  db_name          = var.db_name
  db_username      = var.db_username
  db_password      = var.db_password
  db_endpoint      = module.rds.address
}