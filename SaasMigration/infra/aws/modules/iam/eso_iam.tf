# IAM Policy for External Secrets Operator (ESO)
# Allows the cluster to read secrets from AWS Secrets Manager.

resource "aws_iam_policy" "eso_policy" {
  name        = "EKSExternalSecretsPolicy"
  path        = "/"
  description = "Allow EKS pods to read secrets from AWS Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Effect   = "Allow"
        Resource = "*" # Scope this to specific ARNs for production
      }
    ]
  })
}

# Create IAM Role for Service Account (IRSA) using the EKS module helper
module "eso_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.0"

  role_name = "external-secrets-operator-role"
  
  role_policy_arns = {
    policy = aws_iam_policy.eso_policy.arn
  }

  oidc_providers = {
    main = {
      provider_arn               = var.oidc_provider_arn
      namespace_service_accounts = ["external-secrets:external-secrets-sa"]
    }
  }
}

variable "oidc_provider_arn" {
  type = string
}

output "eso_role_arn" {
  value = module.eso_role.iam_role_arn
}
