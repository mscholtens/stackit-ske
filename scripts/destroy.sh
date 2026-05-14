#!/bin/bash
set -e

TF_DIR="$(cd "$(dirname "$0")/../terraform" && pwd)"

echo "Destroying cluster and all resources..."
terraform -chdir="$TF_DIR" destroy -auto-approve

echo "Cleanup complete."