# EKS Module: Managed Kubernetes Cluster
# Provisions the control plane and managed node groups.

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = "saas-stock-cluster"
  cluster_version = "1.29"

  vpc_id     = var.vpc_id
  subnet_ids = var.private_subnets

  # EKS Managed Node Group(s)
  eks_managed_node_groups = {
    core_nodes = {
      name           = "core-node-group"
      instance_types = ["t3.medium"] # Small instance for Dev

      min_size     = 1
      max_size     = 3
      desired_size = 2

      # Labels for pod scheduling
      labels = {
        role = "core"
      }
    }
  }

  # Enable OIDC for IAM Roles for Service Accounts (IRSA)
  enable_cluster_creator_admin_permissions = true

  tags = {
    Environment = "dev"
    Terraform   = "true"
  }
}

variable "vpc_id" {
  type = string
}

variable "private_subnets" {
  type = list(string)
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  value = module.eks.cluster_certificate_authority_data
}
