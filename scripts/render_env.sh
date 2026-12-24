#!/usr/bin/env bash
# Build airflow/.env from SSM Parameter Store. Run ON THE SERVER.
# Usage: ./scripts/render_env.sh [dev|prod]
set -euo pipefail

ENV="${1:-dev}"
P="/cdebite/${ENV}/airflow"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ENV_FILE="${SCRIPT_DIR}/../airflow/.env"

get() { aws ssm get-parameter --name "$P/$1" --with-decryption --query Parameter.Value --output text; }

# Fetch first, so any failure stops the script (see note below)
FERNET=$(get fernet_key)
PG_PASS=$(get postgres_password)
JWT=$(get secret_key)
ADMIN_PASS=$(get admin_password)

umask 077   # any file created from here on is readable by the owner only
cat > "$ENV_FILE" <<EOF
FERNET_KEY=${FERNET}
POSTGRES_PASSWORD=${PG_PASS}
AIRFLOW__API_AUTH__JWT_SECRET=${JWT}
_AIRFLOW_WWW_USER_PASSWORD=${ADMIN_PASS}
AIRFLOW_UID=$(id -u)
EOF

echo "Wrote $ENV_FILE: $(wc -l < "$ENV_FILE") lines, mode $(stat -c %a "$ENV_FILE")"