provider "stackit" {
  service_account_key_path = "${path.module}/../sa-key.json"
  default_region           = var.region
}

provider "kubernetes" {
  host = yamldecode(stackit_ske_kubeconfig.ske_kubeconfig_01.kube_config).clusters[0].cluster.server
  client_certificate = base64decode(
    yamldecode(stackit_ske_kubeconfig.ske_kubeconfig_01.kube_config).users[0].user["client-certificate-data"]
  )
  client_key = base64decode(
    yamldecode(stackit_ske_kubeconfig.ske_kubeconfig_01.kube_config).users[0].user["client-key-data"]
  )
  cluster_ca_certificate = base64decode(
    yamldecode(stackit_ske_kubeconfig.ske_kubeconfig_01.kube_config).clusters[0].cluster["certificate-authority-data"]
  )
}

resource "stackit_ske_cluster" "ske_cluster_01" {
  project_id             = var.project_id
  name                   = var.cluster_name
  kubernetes_version_min = var.k8s_version

  node_pools = [
    {
      name    = "default-pool"
      machine_type   = var.node_type
      minimum = var.node_count
      maximum = var.node_count
      availability_zones = ["${var.region}-1"]
      os_version_min = "4593.2.0"
      os_name        = "flatcar"
    }
  ]
}

resource "stackit_ske_kubeconfig" "ske_kubeconfig_01" {
  project_id   = var.project_id
  cluster_name = stackit_ske_cluster.ske_cluster_01.name
  refresh      = true
}

resource "kubernetes_namespace" "demo" {
  metadata {
    name = "demo"
  }
}

resource "kubernetes_deployment" "nginx" {
  metadata {
    name      = "nginx-deployment"
    namespace = kubernetes_namespace.demo.metadata[0].name
    labels = {
      app = "nginx"
    }
  }
  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "nginx"
      }
    }
    template {
      metadata {
        labels = {
          app = "nginx"
        }
      }
      spec {
        container {
          name  = "nginx"
          image = "nginx:latest"
          port {                   # was: ports
            container_port = 80
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "nginx" {
  metadata {
    name      = "nginx-service"
    namespace = kubernetes_namespace.demo.metadata[0].name
  }
  spec {
    selector = {
      app = "nginx"
    }
    port {
      port        = 80
      target_port = 80
    }
    type = "LoadBalancer"
  }
}
