# Phase 3, Task 6: Deployment Strategy (Kubernetes)

For a scalable SaaS, **Amazon EKS (Elastic Kubernetes Service)** is the recommended choice on AWS. It provides a managed control plane and integrates seamlessly with AWS IAM, VPC, and ECR.

## 1. Kubernetes Distribution & Management
*   **Orchestrator:** AWS EKS (Managed Node Groups for worker nodes).
*   **Package Management:** **Helm v3**. We will use Helm charts to define our microservice templates (Deployments, Services, HPA, Ingress).
*   **GitOps (Recommended):** **ArgoCD**. Instead of pushing from CI, ArgoCD "pulls" the desired state from our `infra/helm` folder. This ensures the cluster always matches the Git repository.

## 2. Environment Promotion Strategy
We will use three distinct environments, each in its own Kubernetes namespace or AWS account:
1.  **Dev (Development):** Namespace `dev`. Automatic deployment on `main` branch updates.
2.  **Stage (Staging/QA):** Namespace `stage`. Pre-production environment for integration testing.
3.  **Prod (Production):** Namespace `prod`. Requires manual approval and uses **Canary Deployments**.

## 3. Deployment Patterns
*   **Canary Deployments:** Use **Argo Rollouts** or **Istio** to shift traffic gradually (e.g., 5% -> 25% -> 50% -> 100%) to a new version.
*   **Autoscaling:**
    *   **HPA (Horizontal Pod Autoscaler):** Scale pods based on CPU/Memory metrics.
    *   **Karpenter (recommended over Cluster Autoscaler):** Dynamically provision AWS EC2 nodes based on pod resource requests for faster scaling and cost efficiency.

---

# Phase 3, Task 7: Database Design & Storage

In a microservices architecture, **database per service** is a core principle to avoid "distributed monoliths."

## 1. Database Selection (Polyglot Persistence)
| Service | Database Choice | Reason |
| :--- | :--- | :--- |
| **Auth Service** | **Amazon RDS PostgreSQL** | Relational data, strong ACID compliance for users/roles. |
| **Tenant Manager** | **Amazon RDS PostgreSQL** | Complex relational data for subscriptions and billing. |
| **Ingestion/Processor** | **Amazon DynamoDB** | High-throughput, low-latency NoSQL for raw stock data. |
| **Prediction Engine** | **Amazon S3 / InfluxDB** | S3 for ML model artifacts; InfluxDB (or Timestream) for time-series prediction results. |

## 2. Multi-tenancy Data Isolation Models
For a SaaS, we have three choices:
*   **Silo (Database per tenant):** High isolation, high cost. (Best for Premium/Enterprise).
*   **Bridge (Schema per tenant):** Moderate isolation, shared DB instance.
*   **Pool (Shared DB & Schema):** Lowest cost, uses `tenant_id` column in every table. **(Recommended for initial MVP/Standard tiers).**

## 3. Data Migration from Monolith
To migrate without downtime:
1.  **Phase 1 (Read/Write to Monolith):** Start new services but keep using the old DB.
2.  **Phase 2 (Dual Write):** New services write to BOTH old and new DBs. Use **AWS DMS (Database Migration Service)** for real-time CDC (Change Data Capture).
3.  **Phase 3 (Read from New DB):** Switch read traffic to the new database.
4.  **Phase 4 (Decommission Monolith DB):** Once stable, stop writing to the old DB.

## 4. Backup & Disaster Recovery (DR)
*   **RPO (Recovery Point Objective):** 5 minutes (via RDS Multi-AZ and Point-in-Time Recovery).
*   **RTO (Recovery Time Objective):** < 1 hour.
*   **Cross-Region Backups:** Periodically copy RDS snapshots to a secondary AWS region (e.g., `us-east-1` to `us-west-2`).

---

### Next Phase Preview: Phase 3 (Cont.) & Phase 4 - IaC, Secrets & Ops
We will now move to **Task 8: Infrastructure as Code (Terraform)** and **Task 9: Secrets Management**.

**Shall I proceed with Task 8: Terraform and Task 9: Secrets Management?**
