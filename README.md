
# Cloud App Infra Starter (AWS + Azure)

Provision secure cloud infra on **AWS** (VPC, RDS, ECR, EKS) and **Azure** (RG, VNet, MySQL Flexible Server, ACR, AKS), 
deploy a **Flask + MySQL** backend with a **React** UI, and wire **CI/CD** using **GitHub Actions → Jenkins**.

## Quick Start (Local Dev)
```bash
cp app/backend/.env.example app/backend/.env
docker compose up --build
# UI:  http://localhost:8080
# API: http://localhost:5000/api/healthz
```
See `docs/architecture.md` for diagrams and `docs/runbook.md` for step-by-step on both clouds.
