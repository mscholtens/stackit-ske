#!/bin/bash
set -e

# Store the repo root (one level above this script's directory)
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TF_DIR="$ROOT_DIR/terraform"

echo "Initializing Terraform..."
terraform -chdir="$TF_DIR" init

echo "Applying Terraform configuration..."
terraform -chdir="$TF_DIR" apply -auto-approve

# Poll until the IP appears (up to 5 minutes).
echo "Waiting for LoadBalancer IP to be assigned..."
MAX_WAIT=300   # seconds
INTERVAL=10
ELAPSED=0

while true; do
  PUBLIC_URL=$(terraform -chdir="$TF_DIR" output -raw public_url 2>/dev/null || true)

  # The fallback message from outputs.tf contains "not yet assigned" — skip it
  if [[ "$PUBLIC_URL" == http://* ]]; then
    break
  fi

  if (( ELAPSED >= MAX_WAIT )); then
    echo "ERROR: LoadBalancer IP was not assigned within ${MAX_WAIT}s. Check your cloud provider console."
    exit 1
  fi

  echo "  IP not ready yet, retrying in ${INTERVAL}s... (${ELAPSED}s elapsed)"
  sleep "$INTERVAL"
  ELAPSED=$(( ELAPSED + INTERVAL ))
done

echo "Cluster setup complete. Public URL: $PUBLIC_URL"

# Retry for up to 2 minutes to allow the pod to start and LB to route traffic.
echo "Verifying nginx is reachable at $PUBLIC_URL ..."
MAX_CURL=120
CURL_ELAPSED=0

until curl --silent --max-time 5 "$PUBLIC_URL" | grep -q "Welcome to nginx"; do
  if (( CURL_ELAPSED >= MAX_CURL )); then
    echo "ERROR: nginx welcome page not found at $PUBLIC_URL after ${MAX_CURL}s."
    exit 1
  fi
  echo "  nginx not ready yet, retrying in 10s... (${CURL_ELAPSED}s elapsed)"
  sleep 10
  CURL_ELAPSED=$(( CURL_ELAPSED + 10 ))
done

echo "SUCCESS: nginx welcome page confirmed at $PUBLIC_URL"
echo "Open in your browser: $PUBLIC_URL"