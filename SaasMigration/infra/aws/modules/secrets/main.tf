# Secrets Module: AWS Secrets Manager
# Provisions a secret for microservice credentials (e.g., DB Password).

resource "aws_secretsmanager_secret" "db_credentials" {
  name        = "saas/dev/auth-service/db-credentials"
  description = "Database credentials for Auth Service"
  
  recovery_window_in_days = 7 # Allow recovery if deleted by mistake in Dev

  tags = {
    Environment = "dev"
    Service     = "auth-service"
  }
}

resource "aws_secretsmanager_secret_version" "db_credentials_version" {
  secret_id     = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    username = "dbadmin"
    password = var.db_password # Injected via terraform.tfvars or environment variable
    host     = var.db_host
    port     = 5432
    dbname   = "authdb"
  })
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "db_host" {
  type = string
}

output "secret_arn" {
  value = aws_secretsmanager_secret.db_credentials.arn
}
