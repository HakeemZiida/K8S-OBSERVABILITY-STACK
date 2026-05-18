resource "kubernetes_config_map" "fluent_bit_config" {
  metadata {
    name      = "fluent-bit-config"
    namespace = kubernetes_namespace_v1.logging.metadata[0].name
  }

  data = {
    "fluent-bit.conf" = <<-EOF
      [SERVICE]
          Flush         5
          Daemon        Off
          Log_Level     info
          Parsers_File  parsers.conf

      # Tail all container logs from the node
      [INPUT]
          Name              tail
          Path              /var/log/containers/*.log
          Parser            docker
          Tag               kube.*
          Refresh_Interval  5
          Mem_Buf_Limit     50MB
          Skip_Long_Lines   On

      # Add Kubernetes metadata (namespace, pod name, labels…)
      [FILTER]
          Name                kubernetes
          Match               kube.*
          Kube_URL            https://kubernetes.default.svc:443
          Kube_CA_File        /var/run/secrets/kubernetes.io/serviceaccount/ca.crt
          Kube_Token_File     /var/run/secrets/kubernetes.io/serviceaccount/token
          Merge_Log           On
          Keep_Log            Off
          K8S-Logging.Parser  On
          K8S-Logging.Exclude On

      # Send to Elasticsearch
      [OUTPUT]
          Name            es
          Match           kube.*
          Host            elasticsearch-master.elastic.svc.cluster.local
          Port            9200
          Logstash_Format On
          Logstash_Prefix fluentbit
          Retry_Limit     False
          tls             Off
    EOF

    "parsers.conf" = <<-EOF
      [PARSER]
          Name        docker
          Format      json
          Time_Key    time
          Time_Format %Y-%m-%dT%H:%M:%S.%L
          Time_Keep   On
    EOF
  }
}