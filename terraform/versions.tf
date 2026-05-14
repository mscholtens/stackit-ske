terraform {
  required_version = ">= 1.0"
  required_providers {
    stackit = {
      source = "stackitcloud/stackit"
      version = "~> 0.38"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}
