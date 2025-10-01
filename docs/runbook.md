
# Runbook: Both Clouds (AWS + Azure)

## Phase 0 — Prereqs
- Terraform ≥1.5, Docker, kubectl, AWS CLI, Azure CLI, Node 18+, Git

## Phase 1 — AWS
```bash
cd terraform/aws && terraform init && terraform apply -auto-approve
aws eks update-kubeconfig --name $(terraform output -raw eks_cluster_name) --region $(terraform output -raw region 2>/dev/null || echo us-east-1)
kubectl get nodes
```
Gather outputs: `db_endpoint`, `ecr_backend`, `ecr_frontend`, `eks_cluster_name`.

## Phase 2 — Azure
```bash
cd terraform/azure && terraform init && terraform apply -auto-approve
az aks get-credentials -g $(terraform output -raw project)-rg -n bookapp-aks --overwrite-existing
kubectl get nodes
```
Gather outputs: `mysql_fqdn`, `acr_login_server`.

## Phase 3 — Deploy to EKS (AWS)
```bash
kubectl apply -f k8s/namespace.yaml
kubectl -n bookapp delete secret db-credentials --ignore-not-found
kubectl -n bookapp create secret generic db-credentials   --from-literal=DB_HOST="$(cd terraform/aws && terraform output -raw db_endpoint)"   --from-literal=DB_PORT="3306"   --from-literal=DB_USER="bookuser"   --from-literal=DB_PASS="bookpass"   --from-literal=DB_NAME="bookdb"

kubectl -n bookapp apply -f k8s/backend.yaml
kubectl -n bookapp apply -f k8s/frontend.yaml
kubectl -n bookapp patch service frontend -p '{"spec":{"type":"LoadBalancer"}}'
kubectl -n bookapp get svc frontend -w
```

## Phase 4 — Deploy to AKS (Azure)
```bash
kubectl apply -f k8s/namespace.yaml
kubectl -n bookapp delete secret db-credentials --ignore-not-found
kubectl -n bookapp create secret generic db-credentials   --from-literal=DB_HOST="$(cd terraform/azure && terraform output -raw mysql_fqdn)"   --from-literal=DB_PORT="3306"   --from-literal=DB_USER="bookuser"   --from-literal=DB_PASS="bookpass"   --from-literal=DB_NAME="bookdb"

kubectl -n bookapp apply -f k8s/backend.yaml
kubectl -n bookapp apply -f k8s/frontend.yaml
kubectl -n bookapp patch service frontend -p '{"spec":{"type":"LoadBalancer"}}'
kubectl -n bookapp get svc frontend -w
```

## Phase 5 — CI/CD
- Set GitHub repo secrets:
  - AWS: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`
  - Jenkins: `JENKINS_URL`, `JENKINS_USER`, `JENKINS_TOKEN`
  - (Optional Azure) `AZURE_CREDENTIALS`, `ACR_NAME`, `ACR_LOGIN_SERVER`, `ACR_USERNAME`, `ACR_PASSWORD`
- Push to `main` to build & push images and trigger Jenkins.
