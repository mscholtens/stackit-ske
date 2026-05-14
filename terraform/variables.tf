variable "project_id" {
  description = "The project ID for STACKIT"
  type        = string
  # No default — value is supplied via terraform.tfvars
}

variable "region" {
  description = "The region for cluster deployment"
  type        = string
  default     = "eu01"
}

variable "cluster_name" {
  description = "Name of the Kubernetes cluster"
  type        = string
  default     = "test-cl-01"
}

variable "node_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 1
}

variable "node_type" {
  description = "Machine type for worker nodes"
  type        = string
  default     = "g2i.2"
}

variable "k8s_version" {
  description = "Minimum Kubernetes version to deploy"
  type        = string
  default     = "1.33.11"
}
