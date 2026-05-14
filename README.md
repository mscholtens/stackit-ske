# STACKIT Kubernetes Demo

This repository demonstrates how to provision a simple Kubernetes cluster on STACKIT, deploy an NGINX service, and expose it via a public LoadBalancer.

## Prerequisites

- Terraform ≥ 1.0
- STACKIT account with a service account key (`sa-key.json`) in the project root
- `kubectl` installed and configured (the scripts will set the kubeconfig automatically)

## Setup

1. **Place your STACKIT service account key**  
   Copy your `sa-key.json` into the project root.  
   **Do not commit this file to version control.** *(only if the file contains your keys)*

2. **Create `terraform.tfvars`** (required)  
   Provide your project ID and any overrides in `terraform.tfvars`:

   ```hcl
   project_id   = "your-project-id"   # <‑‑ required
   region       = "eu01"
   cluster_name = "test-cluster"
   node_count   = 1
   node_type    = "standard"
   k8s_version  = "1.28"
   ```

   This file must be present for the deployment to succeed.

## Running the Cluster

```bash
# Make scripts executable (once)
chmod +x scripts/*.sh

# Deploy the cluster and services
./scripts/deploy.sh
```

The script will:

1. Initialize Terraform
2. Apply the configuration (non‑interactive)
3. Output the public URL of the NGINX service

## Checking Status

```bash
./scripts/status.sh
```

This will print cluster info, deployment status, and service status.

## Destroying the Cluster

```bash
./scripts/destroy.sh
```

This removes all resources created by Terraform.

## Architecture

See the [ARCH.md](ARCH.md) file for a deeper dive into design decisions and architecture.

---

**Note:** The `sa-key.json` and `terraform.tfvars` files are intentionally **not** ignored by `.gitignore` so that you can replace them with your own credentials and variable overrides.