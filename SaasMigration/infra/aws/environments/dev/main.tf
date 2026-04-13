# Root Module: Development Environment (Updated for Secrets & Security)

provider "aws" {
  region = "us-east-1"
}

# 1. Network
module "vpc" {
  source = "../../modules/vpc"
}

# 2. Compute (EKS)
module "eks" {
  source          = "../../modules/eks"
  vpc_id          = module.vpc.vpc_id
  private_subnets = module.vpc.private_subnets
}

# 3. Security Groups for RDS
resource "aws_security_group" "rds_sg" {
  name        = "rds-sg"
  description = "Allow EKS nodes to connect to RDS"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    cidr_blocks     = ["10.0.0.0/16"] 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 4. Data (RDS)
module "rds" {
  source               = "../../modules/rds"
  database_subnets     = module.vpc.private_subnets 
  db_security_group_id = aws_security_group.rds_sg.id
}

# 5. Secrets Management (AWS Secrets Manager)
module "secrets" {
  source      = "../../modules/secrets"
  db_host     = module.rds.db_instance_endpoint
  db_password = var.db_password # Passed via TF_VAR_db_password
}

# 6. IAM for EKS (Secrets Access)
module "eso_iam" {
  source            = "../../modules/iam"
  oidc_provider_arn = module.eks.oidc_provider_arn
}

variable "db_password" {
  type      = string
  sensitive = true
}

output "eso_role_arn" {
  value = module.eso_iam.eso_role_arn
}
