resource "kubernetes_namespace_v1" "elastic" {
  metadata { name = "elastic" }
}

resource "kubernetes_secret_v1" "elasticsearch_certs" {
  metadata {
    name      = "elasticsearch-master-certs"
    namespace = kubernetes_namespace_v1.elastic.metadata[0].name
  }

  depends_on = [kubernetes_namespace_v1.elastic]
}

resource "helm_release" "elasticsearch" {
  name       = "elasticsearch"
  repository = "https://helm.elastic.co"
  chart      = "elasticsearch"
  namespace  = kubernetes_namespace_v1.elastic.metadata[0].name

  timeout       = 600
  wait          = true
  wait_for_jobs = true

  depends_on = [kubernetes_namespace_v1.elastic]

  values = [
    <<-EOF
    replicas: 1
    minimumMasterNodes: 1
    xpackSecurityEnabled: false
    protocol: http
    createCert: false

    secret:
      enabled: false

    esJavaOpts: "-Xmx128m -Xms128m"

    resources:
      requests:
        cpu: "100m"
        memory: "256Mi"
      limits:
        cpu: "500m"
        memory: "512Mi"

    volumeClaimTemplate:
      resources:
        requests:
          storage: 2Gi

    esConfig:
      elasticsearch.yml: |
        xpack.security.enabled: false
        xpack.security.http.ssl.enabled: false
        xpack.security.transport.ssl.enabled: false
    EOF
  ]
}

resource "helm_release" "kibana" {
  name       = "kibana"
  repository = "https://helm.elastic.co"
  chart      = "kibana"
  namespace  = kubernetes_namespace_v1.elastic.metadata[0].name

  timeout       = 600
  wait          = true
  wait_for_jobs = true

  depends_on = [helm_release.elasticsearch, kubernetes_secret_v1.elasticsearch_certs]

  values = [
    <<-EOF
    elasticsearchHosts: "http://elasticsearch-master:9200"
    protocol: http

    resources:
      requests:
        cpu: "100m"
        memory: "256Mi"
      limits:
        cpu: "500m"
        memory: "512Mi"

    kibanaConfig:
      kibana.yml: |
        xpack.security.enabled: false
        elasticsearch.hosts: ["http://elasticsearch-master:9200"]
    EOF
  ]
}