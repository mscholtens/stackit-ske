# Architecture & Design Decisions

## Overview

This project is a minimal, reproducible example of provisioning a Kubernetes cluster on STACKIT using Terraform. It demonstrates:

1. **Infrastructure as Code** – All resources are defined declaratively in Terraform.
2. **Provider Abstraction** – Uses the official `stackitcloud/stackit` provider for cluster creation and the `hashicorp/kubernetes` provider for deploying workloads.
3. **Automation Scripts** – Bash scripts (`deploy.sh`, `status.sh`, `destroy.sh`) wrap Terraform commands to simplify the workflow.
4. **Secure Secrets** – The STACKIT service account key (`sa-key.json`) is kept out of version control and is referenced by the provider.

## Terraform Structure

- **`main.tf`** – Declares the STACKIT SKE cluster, kubeconfig, and a simple NGINX deployment.
- **`variables.tf`** – Provides defaults for a small cluster; can be overridden via `terraform.tfvars`.
- **`outputs.tf`** – Exposes the cluster endpoint, kubeconfig, and the public IP of the NGINX service.
- **`versions.tf`** – Locks provider versions to ensure reproducibility.

## Provider Choices

- **`stackitcloud/stackit`** – Official provider for STACKIT resources. The `stackit_ske_cluster` resource creates a Kubernetes cluster, and `stackit_ske_kubeconfig` fetches the kubeconfig.
- **`hashicorp/kubernetes`** – Standard provider for managing Kubernetes resources (namespaces, deployments, services).

## Deployment Flow

1. **`deploy.sh`**  
   * Changes into the `terraform/` directory.  
   * Runs `terraform init` and `terraform apply -auto-approve`.  
   * Captures the public URL from `terraform output public_url`.

2. **`status.sh`**  
   * Sets `KUBECONFIG` from the generated kubeconfig.  
   * Uses `kubectl` to display cluster info, deployment status, and service status.

3. **`destroy.sh`**  
   * Runs `terraform destroy -auto-approve` to clean up all resources.

## Security & Best Practices

- **Secrets** – `sa-key.json` is excluded from Git and should be stored securely (e.g., environment variable, secret manager).
- **State Management** – Terraform state is stored locally (`terraform.tfstate`). For production, consider remote state backends (S3, GCS, Terraform Cloud).
- **Idempotency** – Terraform ensures that repeated `apply` or `destroy` commands are safe and idempotent.

## Extensibility

- Add more node pools or adjust machine types by editing `node_pools` in `main.tf`.
- Replace the NGINX deployment with your own application.
- Integrate CI/CD pipelines to automate `deploy.sh` and `destroy.sh`.

## Summary

This repository provides a quick, repeatable way to spin up a small Kubernetes cluster on STACKIT, deploy a sample workload, and expose it publicly. It serves as a foundation for more complex workloads and can be extended to fit production needs.