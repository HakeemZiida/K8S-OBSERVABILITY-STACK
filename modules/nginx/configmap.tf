resource "kubernetes_config_map" "nginx_config" {
  metadata {
    name      = "nginx-custom-config"
    namespace = "nginx"
  }

  data = {
    "default.conf" = <<-EOF
      server {
        listen 80;

        location / {
          add_header server_ip $server_addr always;

          # Return pod IP as plain text body
          return 200 "$server_addr\n";
        }
      }
    EOF
  }
}