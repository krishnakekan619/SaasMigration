# Phase 4, Task 10: Observability & Monitoring

A production-grade SaaS requires deep visibility into service health, performance, and user behavior. We will adopt the **L.G.T.M. Stack** (Loki, Grafana, Tempo, Mimir) or the standard **Prometheus/Grafana** stack.

## 1. Metrics (Prometheus + Grafana)
*   **Infrastructure Metrics:** CPU, Memory, Disk, Network for EKS nodes and RDS.
*   **Application Metrics:** We will use **Prometheus SDKs** in each service to expose the "Golden Signals":
    *   **Latency:** Time to service a request.
    *   **Traffic:** Demand placed on the system.
    *   **Errors:** Rate of requests that fail.
    *   **Saturation:** How "full" the service is.
*   **Dashboards:** Centralized Grafana dashboards for each microservice and tenant.

## 2. Logging (Loki / FluentBit)
*   **Log Collection:** Use **FluentBit** as a DaemonSet in Kubernetes to scrape logs from all containers.
*   **Log Storage:** **Grafana Loki** (cost-effective, indexed by labels).
*   **Retention:** 14 days for Dev/Stage, 90 days (or more for compliance) for Prod.

## 3. Tracing (OpenTelemetry + Jaeger)
*   **Distributed Tracing:** Critical for microservices. We will use **OpenTelemetry (OTel)** instrumentation.
*   **Visualization:** **Jaeger** or **Grafana Tempo** to visualize the lifecycle of a single request across `API Gateway -> Auth -> Prediction Engine -> DB`.

## 4. Alerts & SLOs
*   **Alertmanager:** Send critical alerts to **PagerDuty**, **Slack**, or **Opsgenie**.
*   **SLIs (Service Level Indicators):** e.g., "99.9% of stock prediction requests succeed."
*   **SLOs (Service Level Objectives):** Target values for SLIs.

---

# Phase 4, Task 11: Security Best Practices

Security is "Job Zero." We will implement a **Defense-in-Depth** strategy.

## 1. IAM Design (Least Privilege)
*   **IRSA (IAM Roles for Service Accounts):** Map AWS IAM roles directly to Kubernetes Service Accounts.
    *   Example: `prediction-engine` pod only has permission to read from its specific S3 bucket and DynamoDB table. No access to other RDS instances.
*   **OIDC for GitHub Actions:** Use **IAM Identity Providers** to allow GitHub to assume a role in AWS without long-lived credentials.

## 2. Network Security (VPC Design)
*   **Private Subnets:** EKS worker nodes and RDS instances stay in private subnets with NO direct internet access.
*   **NAT Gateway:** For outbound traffic (e.g., fetching external stock data).
*   **Ingress Controller:** Use **AWS Load Balancer Controller** with **WAF (Web Application Firewall)** to block SQL injection and DDoS attacks.
*   **Network Policies:** Use **Calico** or native K8s network policies to restrict pod-to-pod communication (e.g., `ingestion-service` should NOT talk to `auth-service` directly).

## 3. Container & Dependency Security
*   **SCA (Software Composition Analysis):** Use `npm audit`, `pip-audit`, or **Snyk** in CI/CD to find vulnerable libraries.
*   **Runtime Security:** **Falco** or **Aqua Security** to detect suspicious activity inside containers (e.g., a shell being opened in production).

## 4. Zero-Trust Principles
*   **Mutual TLS (mTLS):** Use a Service Mesh like **Istio** or **Linkerd** to encrypt all internal traffic between microservices and verify service identity.

---

### Next Phase Preview: Phase 5 - Cost, Migration & Execution
We are entering the final phase. We'll cover **Cost Optimization**, the **Migration Strategy (Strangler Pattern)**, and the **Step-by-Step Execution Plan**.

**Shall I proceed with Task 12: Cost Optimization and Task 13: Migration Strategy?**
