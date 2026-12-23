#!/usr/bin/env bash
# Store (or rotate) the Frankfurt partner config in SSM.
# Usage: ./scripts/frankfurt_setup.sh [dev|prod]
set -euo pipefail

ENV="${1:-dev}"
P="/cdebite/${ENV}/frankfurt"

# Non-secret config: edit here if the partner changes it
BUCKET="cde-capstone-project"
PREFIX="cdebite/"
REGION="eu-central-1"

# Secrets: typed at run time, never stored in this file
echo -n "Partner access key ID: ";     read -s KID;  echo
echo -n "Partner secret access key: "; read -s KSEC; echo

# Basic sanity checks before saving
[[ ${#KID}  -eq 20 ]] || { echo "Access key ID must be 20 characters" >&2; exit 1; }
[[ ${#KSEC} -eq 20 ]] || { echo "Secret key must be 40 characters"   >&2; exit 1; }

aws ssm put-parameter --name "$P/access_key_id"     --type SecureString --value "$KID"  --overwrite > /dev/null
aws ssm put-parameter --name "$P/secret_access_key" --type SecureString --value "$KSEC" --overwrite > /dev/null
aws ssm put-parameter --name "$P/bucket" --type string --value "$BUCKET" --overwrite > /dev/null
aws ssm put-parameter --name "$P/prefix" --type string --value "$PREFIX" --overwrite > /dev/null
aws ssm put-parameter --name "$P/region" --type string --value "$REGION" --overwrite > /dev/null

unset KID KSEC
echo "Saved to $P/"