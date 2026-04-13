# Phase 1, Task 2: Repository Strategy (GitHub)

For a team of 5–15 engineers managing a SaaS platform, I recommend a **Hybrid Mono-repo approach**. This balances the ease of shared libraries and consistent tooling with the need for independent deployment cycles.

## 1. Repository Structure (Mono-repo)
We will use a single repository for all microservices, shared libraries, and infrastructure code. This simplifies cross-service changes and CI/CD orchestration.

### Recommended Folder Structure:
```text
saas-stock-prediction/
├── .github/                   # GitHub Actions workflows (CI/CD)
├── libs/                      # Shared internal libraries (npm/pip packages)
│   ├── common-auth/           # JWT validation, RBAC middleware
│   ├── common-logger/         # Standardized logging (JSON/Loki)
│   └── common-proto/          # Shared gRPC/Proto definition files
├── services/                  # Business logic (Microservices)
│   ├── auth-service/          # Identity & Access (Go/Node)
│   ├── ingestion-service/     # Data fetching (Python)
│   ├── prediction-engine/     # ML/AI models (Python)
│   └── tenant-manager/        # SaaS subscription logic (Go)
├── infra/                     # Infrastructure as Code
│   ├── terraform/             # AWS/Multi-cloud modules
│   ├── helm/                  # Kubernetes charts
│   └── docker/                # Shared base images (security-hardened)
├── scripts/                   # DevEx scripts (setup, local run)
└── README.md                  # Project overview & onboarding
```

## 2. Naming Conventions
Consistency is critical for automation and observability.

*   **Repositories/Services:** Kebab-case (`auth-service`, `prediction-engine`).
*   **Docker Images:** `registry.url/project/<service-name>:<tag>`.
*   **Environment Variables:** `SNAKE_UPPER_CASE` (`DB_CONNECTION_STRING`, `AUTH_SERVICE_URL`).
*   **Kubernetes Resources:** Kebab-case (`auth-deployment`, `prediction-hpa`).

## 3. Why Mono-repo for this SaaS?
1.  **Shared Types/Protos:** One source of truth for gRPC `.proto` files ensures all services stay in sync.
2.  **Simplified CI/CD:** One pipeline can detect which services changed and only rebuild those (using path-based filtering in GitHub Actions).
3.  **Standardized Tooling:** Enforce the same linting, formatting, and security scanning across the entire codebase.
4.  **Atomic Commits:** Update a shared library and all dependent services in a single PR.

---

# Phase 1, Task 3: Branching Strategy (SaaS Product)

To maintain a fast-paced SaaS release cycle while ensuring production stability, we will use a **Trunk-Based Development** model with **Short-lived Feature Branches**.

## 1. Recommended Model: Trunk-Based Development
Avoid long-lived branches like `develop` or `release/v1.0`. Instead, all developers merge directly into `main` (the "Trunk").

*   **Main Branch:** Always deployable. Represents the current state of "Staging".
*   **Feature Branches:** Named `feat/JIRA-123-description`. Lives for < 48 hours.
*   **Fix Branches:** Named `fix/JIRA-456-bug-name`.
*   **Tagging:** Use `vX.Y.Z` (SemVer) for production releases.

## 2. Release & Versioning Strategy (SemVer)
We will use **Semantic Versioning (MAJOR.MINOR.PATCH)**.
*   **Automated Tagging:** Use `semantic-release` or `standard-version` in GitHub Actions to auto-generate changelogs and version tags based on commit messages (e.g., `feat: ...`, `fix: ...`, `chore: ...`).

## 3. Hotfix Strategy
1.  Create a branch from the last release tag: `hotfix/v1.2.1`.
2.  Fix the bug and verify.
3.  Merge back to `main` and tag as `v1.2.2`.
4.  Trigger the production deployment pipeline.

---

### Next Phase Preview: Phase 2 - Build & Release Automation
The foundation is set. Next, we will design the **CI/CD Pipeline** and **Containerization Strategy**.

**Shall I proceed with Task 4: CI/CD Pipeline Design and Task 5: Containerization?**
