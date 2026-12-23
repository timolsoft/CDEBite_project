#!/usr/bin/env bash
# Run a SQL statement on Redshift Serverless via the Redshift Data API.
# Works from any folder. Usage:
#   ./scripts/redshift_query.sh "SELECT 1;"
# Optional overrides:
#   WORKGROUP=cdebite-dev-wg DATABASE=analytics ./scripts/redshift_query.sh "..."
set -euo pipefail

SQL="${1:?Usage: redshift_query.sh \"SQL statement\"}"

# Resolve paths relative to THIS script, not the current folder
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TF_DIR="${SCRIPT_DIR}/../terraform/envs/dev"

WORKGROUP="${WORKGROUP:-cdebite-dev-wg}"
DATABASE="${DATABASE:-analytics}"
SECRET_ARN="${SECRET_ARN:-$(terraform -chdir="$TF_DIR" output -raw redshift_admin_secret_arn)}"

# 1. Submit
id=$(aws redshift-data execute-statement \
      --workgroup-name "$WORKGROUP" \
      --database "$DATABASE" \
      --secret-arn "$SECRET_ARN" \
      --sql "$SQL" \
      --query Id --output text)

# 2. Poll until finished
while :; do
  status=$(aws redshift-data describe-statement --id "$id" --query Status --output text)
  case "$status" in
    FINISHED) break ;;
    FAILED|ABORTED)
      echo "Query ${status}:" >&2
      aws redshift-data describe-statement --id "$id" --query Error --output text >&2
      exit 1 ;;
  esac
  sleep 2
done

# 3. Print results, or confirm success for statements with no rows
if [ "$(aws redshift-data describe-statement --id "$id" --query HasResultSet --output text)" = "True" ]; then
  aws redshift-data get-statement-result --id "$id" --query "Records" --output json
else
  echo "OK (no result set)"
fi
