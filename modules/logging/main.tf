resource "kubernetes_namespace_v1" "logging" {
  metadata { name = "logging" }
}

# ServiceAccount
resource "kubernetes_service_account" "fluent_bit" {
  metadata {
    name      = "fluent-bit"
    namespace = kubernetes_namespace_v1.logging.metadata[0].name
  }
}

# Cluster role
resource "kubernetes_cluster_role" "fluent_bit" {
  metadata { name = "fluent-bit" }

  rule {
    api_groups = [""]
    resources  = ["pods", "namespaces"]
    verbs      = ["get", "list", "watch"]
  }
}

# Cluster role Binding
resource "kubernetes_cluster_role_binding" "fluent_bit" {
  metadata { name = "fluent-bit" }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.fluent_bit.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.fluent_bit.metadata[0].name
    namespace = kubernetes_namespace_v1.logging.metadata[0].name
  }
}

# DaemonSet
resource "kubernetes_daemonset" "fluent_bit" {
  metadata {
    name      = "fluent-bit"
    namespace = kubernetes_namespace_v1.logging.metadata[0].name
    labels    = { app = "fluent-bit" }
  }

  spec {
    selector {
      match_labels = { app = "fluent-bit" }
    }

    template {
      metadata {
        labels = { app = "fluent-bit" }
      }

      spec {
        service_account_name = kubernetes_service_account.fluent_bit.metadata[0].name

        volume {
          name = "varlog"
          host_path { path = "/var/log" }
        }

        volume {
          name = "varlibdockercontainers"
          host_path { path = "/var/lib/docker/containers" }
        }

        volume {
          name = "fluent-bit-config"
          config_map {
            name = kubernetes_config_map.fluent_bit_config.metadata[0].name
          }
        }

        container {
          name  = "fluent-bit"
          image = "fluent/fluent-bit:2.2"

          volume_mount {
            name       = "varlog"
            mount_path = "/var/log"
            read_only  = true
          }

          volume_mount {
            name       = "varlibdockercontainers"
            mount_path = "/var/lib/docker/containers"
            read_only  = true
          }

          volume_mount {
            name       = "fluent-bit-config"
            mount_path = "/fluent-bit/etc/"
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "128Mi"
            }
            limits = {
              cpu    = "200m"
              memory = "256Mi"
            }
          }
        }
      }
    }
  }
}