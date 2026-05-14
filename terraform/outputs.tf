output "cluster_endpoint" {
  description = "Endpoint of the Kubernetes cluster"
  # stackit_ske_cluster has no .endpoint attribute — read it from the kubeconfig
  value     = yamldecode(stackit_ske_kubeconfig.ske_kubeconfig_01.kube_config).clusters[0].cluster.server
  sensitive = true
}

output "kubeconfig" {
  description = "Kubeconfig for the cluster"
  value       = stackit_ske_kubeconfig.ske_kubeconfig_01.kube_config
  sensitive   = true
}

output "public_url" {
  description = "Public URL of the nginx service"
  value = try(
    "http://${kubernetes_service.nginx.status[0].load_balancer[0].ingress[0].ip}",
    "Load balancer IP not yet assigned — re-run: terraform output public_url"
  )
}