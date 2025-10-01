
#!/usr/bin/env bash
set -euo pipefail
HOST=${1:-localhost}
PORT=${2:-3306}
USER=${3:-bookuser}
PASS=${4:-bookpass}
mysql -h$HOST -P$PORT -u$USER -p$PASS < app/backend/models.sql
