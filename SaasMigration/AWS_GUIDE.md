# ☁️ AWS Production Deployment Guide (Elite DevOps)

This document is the "Source of Truth" for managing the SaaS platform in AWS. It follows industry-standard Elite DevOps (DORA) practices.

## 🛠️ 1. The Toolchain (The "What" & "Why")

| Tool | Purpose | Integration Point |
| :--- | :--- | :--- |
| **Terraform** | Infrastructure as Code (IaC) | Provisions VPC, EKS, RDS, Secrets. |
| **AWS EKS** | Managed Kubernetes | Orchestrates the microservices. |
| **AWS RDS** | Managed PostgreSQL | Private database for Auth/Tenant data. |
| **Secrets Manager** | Secrets Storage | Injected into K8s via External Secrets Operator. |
| **GitHub Actions** | CI/CD Runner | Orchestrates Build, Test, Scan, and Push. |
| **ArgoCD** | GitOps Controller | Synchronizes Cluster state to the `infra/helm` folder. |
| **Argo Rollouts** | Canary Strategy | Handles gradual traffic shifting (10% -> 50% -> 100%). |
| **Checkov/Trivy** | Security Scanners | Scans IaC and Docker images in the pipeline. |

---

## 🏗️ 2. Provisioning Infrastructure (The Setup)

### Step 1: Initialize the Cloud Base
```bash
cd infra/aws/environments/dev
terraform init -backend-config="bucket=your-tf-state-bucket"
terraform plan -var="db_password=YourSecurePassword123"
terraform apply -var="db_password=YourSecurePassword123"
```
*   **Best Practice:** Always run `terraform fmt` and `terraform validate` (automated in CI) before planning.

### Step 2: Connect to the Cluster
```bash
aws eks update-kubeconfig --region us-east-1 --name saas-stock-cluster
```

---

## 🚀 3. The CI/CD Pipeline (The Management)

### The Workflow (Auth Service)
1.  **Validate**: Lints code and enforces an **80% Unit Test Coverage** gate.
2.  **Security**: Runs **Checkov** (infra) and **Trivy** (image) scans.
3.  **Build**: Creates a **Distroless** Docker image (no shell, highly secure).
4.  **Push**: Pushes the image to **Amazon ECR** tagged with the Git SHA.
5.  **GitOps Sync**: **ArgoCD** detects the change and triggers an **Argo Rollout**.

### How to Modify the Pipeline
- **Add a Service**: Copy `services/auth-service`, create a new workflow in `.github/workflows/`, and add a new Helm template in `infra/helm/templates/`.
- **Change Secrets**: Update them in **AWS Secrets Manager**; the External Secrets Operator will sync them to K8s within 1 hour.

---

## 📊 4. Observability & Scaling
- **Logs**: View structured JSON logs in **Grafana Loki**.
- **Metrics**: Check the "Golden Signals" in **Grafana Dashboards**.
- **Scaling**: Update `replicas` in `infra/helm/templates/auth-rollout.yaml` or rely on **HPA** (Horizontal Pod Autoscaler).
