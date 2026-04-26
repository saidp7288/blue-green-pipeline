terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    # Configured via -backend-config in CI pipeline
    bucket = "sai-devops-tf-state"
    key    = "blue-green/terraform.tfstate"
    region = "ap-south-1"
    # DynamoDB table for state locking
    dynamodb_table = "sai-devops-tf-lock"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region
}

# ── Data sources ─────────────────────────────────────────────────────────────
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# ── VPC Module ───────────────────────────────────────────────────────────────
module "vpc" {
  source = "./modules/vpc"

  project_name = var.project_name
  environment  = var.environment
  vpc_cidr     = var.vpc_cidr
  azs          = var.azs
}

# ── ALB Module ───────────────────────────────────────────────────────────────
module "alb" {
  source = "./modules/alb"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id
  public_subnets = module.vpc.public_subnet_ids
}

# ── ECS Module (blue or green, controlled by var.environment) ────────────────
module "ecs" {
  source = "./modules/ecs"

  project_name    = var.project_name
  environment     = var.environment
  aws_region      = var.aws_region
  image_uri       = var.image_uri
  container_port  = var.container_port
  desired_count   = var.desired_count
  cpu             = var.cpu
  memory          = var.memory

  vpc_id          = module.vpc.vpc_id
  private_subnets = module.vpc.private_subnet_ids
  target_group_arn = module.alb.green_target_group_arn

  account_id = data.aws_caller_identity.current.account_id
}

# ── Outputs ──────────────────────────────────────────────────────────────────
output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "blue_target_group_arn" {
  value = module.alb.blue_target_group_arn
}

output "green_target_group_arn" {
  value = module.alb.green_target_group_arn
}

output "listener_arn" {
  value = module.alb.listener_arn
}
