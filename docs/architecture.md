
# Architecture

## Runtime
```mermaid
flowchart LR
  User((Browser))
  LB[LB / Ingress]
  FE[Frontend]
  BE[Flask API]
  DB[(MySQL - Private)]
  User -->|HTTPS| LB --> FE -->|/api| BE --> DB
```

## CI/CD
```mermaid
sequenceDiagram
  participant Dev as git push
  participant GH as GitHub Actions
  participant REG as ECR/ACR
  participant J as Jenkins
  participant K8s as EKS/AKS
  Dev->>GH: push main
  GH->>REG: build & push images
  GH-->>J: trigger deploy job
  J->>K8s: apply manifests / set images
  K8s-->>J: rollout status
```
