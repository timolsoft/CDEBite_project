#!/usr/bin/env bash
# Store (or rotate) the Frankfurt partner config in SSM.
# Usage: ./scripts/frankfurt_setup.sh [dev|prod]
set -euo pipefail

ENV="${1:-dev}"
P="/cdebite/${ENV}/frankfurt"

# Non-secret config: edit here if the partner changes it
BUCKET="cde-capstone-project"
PREFIX="cdebite/"
REGION="____________"

# Secrets: typed at run time, never stored in this file
echo -n "Partner access key ID: ";     read -s KID;  echo
echo -n "Partner secret access key: "; read -s KSEC; echo

# Basic sanity checks before saving
[[ ${#KID}  -eq __ ]] || { echo "Access key ID must be 20 characters" >&2; exit 1; }
[[ ${#KSEC} -eq __ ]] || { echo "Secret key must be 40 characters"   >&2; exit 1; }

aws ssm put-parameter --name "$P/access_key_id"     --type ____________ --value "$KID"  --overwrite > /dev/null
aws ssm put-parameter --name "$P/secret_access_key" --type ____________ --value "$KSEC" --overwrite > /dev/null
aws ssm put-parameter --name "$P/bucket" --type ______ --value "$BUCKET" --overwrite > /dev/null
aws ssm put-parameter --name "$P/prefix" --type ______ --value "$PREFIX" --overwrite > /dev/null
aws ssm put-parameter --name "$P/region" --type ______ --value "$REGION" --overwrite > /dev/null

unset KID KSEC
echo "Saved to $P/"