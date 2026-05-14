#!/bin/bash
set -e

TF_DIR="$(cd "$(dirname "$0")/../terraform" && pwd)"

# Fix: write the kubeconfig in one step, then set KUBECONFIG to its path.
echo "Exporting kubeconfig from Terraform state..."
terraform -chdir="$TF_DIR" output -raw kubeconfig > /tmp/kubeconfig
export KUBECONFIG=/tmp/kubeconfig

echo "Checking cluster status..."
kubectl cluster-info

echo ""
echo "Checking nginx deployment status..."
kubectl get deployments -n demo

echo ""
echo "Checking nginx service status..."
kubectl get services -n demo

echo ""
echo "Cluster health check complete."