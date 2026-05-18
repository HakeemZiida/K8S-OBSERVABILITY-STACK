# Kubernetes Observability Stack

A Terraform project that provisions a local Kubernetes (Minikube) stack with Nginx, Elasticsearch + Kibana, Fluent Bit logging, and Prometheus + Grafana monitoring — all managed via Helm and the Kubernetes provider.

---

## Stack Overview

| Module | What it deploys |
|---|---|
| `nginx` | Nginx deployment (2 replicas) exposed on NodePort 30080 |
| `elasticsearch` | Elasticsearch + Kibana via Helm (Elastic chart repo) |
| `logging` | Fluent Bit DaemonSet forwarding logs to Elasticsearch |
| `monitoring` | Prometheus + Grafana via `kube-prometheus-stack` Helm chart |

---

## Prerequisites

Make sure the following tools are installed and available in your `PATH`:

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.13.0
- [Minikube](https://minikube.sigs.k8s.io/docs/start/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- [Helm](https://helm.sh/docs/intro/install/) >= 3.x

---

## Getting Started

### 1. Start Minikube

```bash
minikube start
```

### 2. Initialise Terraform

From the `terraform/` directory:

```bash
cd terraform
terraform init
```

This downloads the required providers (`hashicorp/kubernetes` and `hashicorp/helm`).

### 3. Plan & Apply

```bash
terraform plan
terraform apply
```

Type `yes` when prompted. The full apply may take a few minutes as Helm waits for pods to be ready.

---

## Project Structure

```
.
├── terraform/
│   ├── main.tf          # Module composition
│   ├── providers.tf     # Kubernetes & Helm provider config (targets Minikube)
│   ├── variables.tf     # Input variables
│   └── outputs.tf       # Output values
└── modules/
    ├── nginx/           # Nginx deployment, service, configmap
    ├── elasticsearch/   # Elasticsearch + Kibana Helm releases
    ├── logging/         # Fluent Bit DaemonSet + RBAC
    └── monitoring/      # kube-prometheus-stack Helm release
```

---

## Teardown

```bash
terraform destroy
```

---

## Notes

- Terraform state is stored locally by default. For team use, configure a [remote backend](https://developer.hashicorp.com/terraform/language/settings/backends/configuration) (e.g. S3 + DynamoDB or Terraform Cloud).
- Elasticsearch security (X-Pack) is disabled for local development. Enable it before any production use.
- The `logging` module depends on `elasticsearch` being ready first — this is handled via `depends_on` in `main.tf`.
