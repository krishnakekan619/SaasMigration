# 🐳 Local Zero-Cloud Development Guide

This guide explains how to run the **entire SaaS platform simulation** on your local machine using standalone Docker containers.

## 🏗️ 1. The Local Architecture (The Simulation)

| Component | Local Container | Cloud Equivalent |
| :--- | :--- | :--- |
| **Registry** | `saas-registry` | Amazon ECR |
| **Database** | `saas-db` | Amazon RDS |
| **Secrets** | `saas-secrets` | AWS Secrets Manager (via LocalStack) |
| **Kubernetes** | `saas-cluster` | Amazon EKS (via K3s) |
| **Runner** | `saas-runner` | GitHub Actions Runner (via standalone container) |

---

## 🚀 2. Getting Started (One-Click Setup)

### Step 1: Initialize the Local Environment
```bash
chmod +x infra/local/setup-local.sh
./infra/local/setup-local.sh
```
This script:
1.  Builds the **Management Runner** image (`saas-runner:latest`).
2.  Starts the Infrastructure stack via **Docker Compose**.
3.  Generates a local `kubeconfig-runner.yaml` for the K8s cluster.

### Step 2: Verify Connectivity
```bash
docker ps --network saas-bridge
```

---

## ⚙️ 3. Running the Local Pipeline
To run the full **Build -> Scan -> Push -> Deploy** loop locally:

```bash
docker run --rm -it \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v $(pwd):/workspace \
  --network saas-bridge \
  saas-runner:latest \
  -c "KUBECONFIG=/workspace/infra/local/kubeconfig-runner.yaml act -W .github/workflows/local-pipeline.yml --container-architecture linux/amd64 --network saas-bridge"
```

---

## 🧪 4. Testing & Manual Modifications

### Testing the API
1. Port-forward the service from the local cluster:
   ```bash
   export KUBECONFIG=infra/local/kubeconfig.yaml
   kubectl port-forward service/auth-service 8080:80
   ```
2. Hit the endpoint: `curl http://localhost:8080/health`

### Modifying Local Infrastructure
- To add a local service (e.g., Redis), update `infra/local/docker-compose.yml` and restart with `docker-compose up -d`.
- To change database credentials, update them in the `saas-db` environment section in the compose file.

---

## 🧹 5. Cleanup
To wipe the environment and all local data:
```bash
docker-compose -f infra/local/docker-compose.yml down -v
```
