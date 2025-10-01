
#!/usr/bin/env bash
set -euo pipefail
BASE=${1:-http://localhost:5000}
curl -s $BASE/api/healthz | jq . || true
curl -s $BASE/api/books | jq . || true
curl -s -X POST $BASE/api/books -H "Content-Type: application/json" -d '{"name":"The Alchemist","author":"Paulo Coelho","price":9.99}' | jq . || true
curl -s $BASE/api/books | jq . || true
