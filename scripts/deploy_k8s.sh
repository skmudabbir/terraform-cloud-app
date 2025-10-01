
#!/usr/bin/env bash
set -euo pipefail
NAMESPACE=${1:-bookapp}
BACKEND_IMAGE=${BACKEND_IMAGE:-"local/backend:dev"}
FRONTEND_IMAGE=${FRONTEND_IMAGE:-"local/frontend:dev"}

kubectl apply -f k8s/namespace.yaml
kubectl -n $NAMESPACE apply -f k8s/secret.yaml

sed "s#REPLACE_REGISTRY/backend:REPLACE_TAG#$BACKEND_IMAGE#g" k8s/backend.yaml > /tmp/backend.yaml
kubectl -n $NAMESPACE apply -f /tmp/backend.yaml

sed "s#REPLACE_REGISTRY/frontend:REPLACE_TAG#$FRONTEND_IMAGE#g" k8s/frontend.yaml > /tmp/frontend.yaml
kubectl -n $NAMESPACE apply -f /tmp/frontend.yaml

kubectl -n $NAMESPACE patch service frontend -p '{"spec":{"type":"LoadBalancer"}}' || true
