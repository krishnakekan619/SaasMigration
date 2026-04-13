# SaaS Stock Prediction Platform

This is a production-grade, multi-tenant SaaS platform for stock forecasting using a microservices architecture.

## 📂 Repository Structure

- `.github/`: CI/CD Workflows (GitHub Actions)
- `libs/`: Shared internal libraries (Common Auth, Logger, Proto definitions)
- `services/`: Business logic microservices
- `infra/`: Infrastructure as Code (Terraform, Helm, Docker)
- `scripts/`: Developer Experience (DevEx) scripts

## 🚀 Getting Started

To set up the local development environment:
1. Run `./scripts/setup-local-env.sh` (Mac/Linux) or `./scripts/setup-local-env.ps1` (Windows)
2. Ensure you have Docker and Kubernetes (kubectl) installed.

## 🌿 Branching Strategy

We follow **Trunk-Based Development**.
- Merge to `main` for Dev/Staging deployments.
- Tag `vX.Y.Z` for Production releases.
