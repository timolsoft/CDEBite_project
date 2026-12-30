#!/usr/bin/env bash
# Start, stop or check the Airflow EC2 instance.
# Usage: ./scripts/airflow_ec2.sh start|stop|status|connect|ui
set -euo pipefail

ACTION="${1:?Usage: airflow_ec2.sh start|stop|status|connect|ui}"

# Find the instance ID from Terraform outputs (works from any folder)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TF_DIR="${SCRIPT_DIR}/../terraform/envs/dev"
INSTANCE_ID=$(terraform -chdir="$TF_DIR" output -raw airflow_instance_id)   # ← blank 1

case "$ACTION" in
  start)
    aws ec2 start-instances --instance-ids "$INSTANCE_ID" > /dev/null        # ← blank 2
    echo "Starting $INSTANCE_ID ..."
    aws ec2 wait instance-running --instance-ids "$INSTANCE_ID"
    echo "Running."
    ;;
  stop)
    aws ec2 stop-instances --instance-ids "$INSTANCE_ID" > /dev/null         # ← blank 3
    echo "Stopping $INSTANCE_ID ..."
    aws ec2 wait instance-stopped --instance-ids "$INSTANCE_ID"              # ← blank 4
    echo "Stopped. Compute charges have stopped."
    ;;
  status)
    aws ec2 describe-instances --instance-ids "$INSTANCE_ID" \
      --query "Reservations[0].Instances[0].State.Name" --output text
    ;;
    connect)
    aws ssm start-session --target "$INSTANCE_ID"
    ;;
    ui)
    echo "Airflow UI: http://localhost:8080  (Ctrl+C to close)"
    aws ssm start-session --target "$INSTANCE_ID" \
      --document-name AWS-StartPortForwardingSession \
      --parameters '{"portNumber":["8080"],"localPortNumber":["8080"]}'
    ;;
  *)
    echo "Unknown action: $ACTION (use start|stop|status|connect|ui)" >&2
    exit 1
    ;;
esac