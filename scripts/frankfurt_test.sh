#!/usr/bin/env bash
# Check the stored Frankfurt keys can list the partner folder.
# Usage: ./scripts/frankfurt_test.sh [dev|prod]
set -euo pipefail

ENV="${1:-dev}"
P="/cdebite/${ENV}/frankfurt"
get() { aws ssm get-parameter --name "$P/$1" --with-decryption --query Parameter.Value --output text; }

BUCKET=$(get bucket); PREFIX=$(get prefix); REGION=$(get region)
KID=$(get access_key_id); KSEC=$(get secret_access_key)

echo "Reading: s3://$BUCKET/$PREFIX ($REGION)"
(
  unset AWS_PROFILE
  AWS_ACCESS_KEY_ID="$KID" AWS_SECRET_ACCESS_KEY="$KSEC" \
    aws s3 ls "s3://$BUCKET/$PREFIX" --region "$REGION"
)