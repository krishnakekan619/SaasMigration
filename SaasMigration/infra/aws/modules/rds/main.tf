# RDS Module: Managed PostgreSQL
# Provisions a private database for microservices.

module "db" {
  source  = "terraform-aws-modules/rds/aws"
  version = "~> 6.0"

  identifier = "saas-stock-db"

  engine            = "postgres"
  engine_version    = "16.1"
  instance_class    = "db.t3.micro" # Free tier/low cost for Dev
  allocated_storage = 20

  db_name  = "authdb"
  username = "dbadmin"
  port     = "5432"

  vpc_security_group_ids = [var.db_security_group_id]
  maintenance_window     = "Mon:00:00-Mon:03:00"
  backup_window          = "03:00-06:00"

  # DB subnet group
  create_db_subnet_group = true
  subnet_ids             = var.database_subnets

  family = "postgres16"
  major_engine_version = "16"

  deletion_protection = false # Set to true for Prod

  tags = {
    Environment = "dev"
    Terraform   = "true"
  }
}

variable "database_subnets" {
  type = list(string)
}

variable "db_security_group_id" {
  type = string
}
