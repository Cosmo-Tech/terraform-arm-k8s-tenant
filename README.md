# Terraform ARM v3 k8s tenant

[![Terraform](https://img.shields.io/badge/Terraform-Modules-844FBA?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Backend: azurerm](https://img.shields.io/badge/Backend-azurerm-0078D4?logo=microsoftazure&logoColor=white)](https://developer.hashicorp.com/terraform/language/settings/backends/azurerm)
[![Provider: kubernetes](https://img.shields.io/badge/Provider-kubernetes-326CE5?logo=kubernetes&logoColor=white)](https://registry.terraform.io/providers/hashicorp/kubernetes/latest)
[![Provider: helm](https://img.shields.io/badge/Provider-helm-0F1689?logo=helm&logoColor=white)](https://registry.terraform.io/providers/hashicorp/helm/latest)
[![Provider: kubectl](https://img.shields.io/badge/Provider-kubectl-2C3E50)](https://registry.terraform.io/providers/alekc/kubectl/latest)
[![Provider: template](https://img.shields.io/badge/Provider-template-623CE4)](https://registry.terraform.io/providers/hashicorp/template/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

`terraform-arm-k8s-tenant` module to deploy a **Cosmo Tech tenant stack** on a Kubernetes cluster.

This repository orchestrates several Terraform sub-modules to install and configure tenant services (API, PostgreSQL, Redis, Argo Workflows, MinIO, cert-manager or custom TLS, optional RabbitMQ, Grafana dashboards) using the **Helm** and **Kubernetes** providers.

This module is designed to be run as a **tenant layer**. It typically consumes an upstream “tenant infrastructure” Terraform state via `terraform_remote_state` (AzureRM backend) and deploys tenant applications inside a Kubernetes namespace.

Highlights:

- Uses **Helm releases** for most in-cluster components.
- Can manage TLS through **Let’s Encrypt via cert-manager** or via a **custom pre-provisioned TLS secret**.
- Generates a tenant summary using a `template_file` (`summary.tpl.md`).

## Diagrams

### High-level architecture

```mermaid
flowchart TB
  subgraph Azure
    RS[(AzureRM Remote State\ntenant_infra)]
  end

  subgraph Kubernetes Cluster
    NS[Namespace: kubernetes_tenant_namespace]

    CM["cert-manager (optional)"]
    TLS[(TLS Secret)]

    API["Cosmo Tech API (helm_release)"]
    PG["PostgreSQL (create-postgresql-db)"]
    RDS["Redis (create-redis-stack)"]
    ARGO["Argo Workflows (create-argo)"]
    MINIO["MinIO (create-minio)"]
    GRAFANA["Grafana dashboards (create-grafana-dashboard)"]
  end

  RS -->|outputs| API
  RS -->|outputs| PG

  CM --> TLS
  TLS --> API

  PG --> API
  RDS --> API
  MINIO --> ARGO
  ARGO --> API
  PG --> GRAFANA
```

### Deployment flow (Terraform orchestration)

```mermaid
flowchart TD
  A[terraform init] --> B[terraform plan]
  B --> C{tls_certificate_type}

  %% Branche TLS
  C -->|let_s_encrypt| CM["Deploy create-cert-manager"]
  C -->|custom| CTLS["Deploy create-secret-tls"]
  C -->|none| NOPTLS["Skip TLS modules"]

  %% Branche Déploiement
  C --> PG["Deploy create-postgresql-db"]
  C --> MINIO["Deploy create-minio (if enabled)"]
  C --> ARGO["Deploy create-argo (if enabled)"]
  C --> REDIS["Deploy create-redis-stack (if enabled)"]
  C --> API["Deploy create-cosmotech-api (if enabled)"]
  C --> DASH["Deploy create-grafana-dashboard (if enabled)"]

  %% Dépendances
  PG --> API
  REDIS --> API
  ARGO --> API

  %% --- STYLE MODIFIÉ ---
  %% Changement du background pour le bloc de décision TLS
  style C fill:#326ce5,color:#fff,stroke:#035a9d,stroke-width:2px
```

## Features

- Deploy Cosmo Tech API (Helm chart from GitHub Container Registry as OCI)
- Deploy PostgreSQL (Bitnami chart) and expose credentials as outputs to other modules
- Deploy Redis stack (Bitnami Redis chart) and wire credentials to API
- Deploy Argo Workflows (Bitnami chart) and optionally connect it to MinIO for artifact storage
- Deploy MinIO (Bitnami chart)
- Deploy cert-manager integration for tenant TLS (`tls_certificate_type = "let_s_encrypt"`)
- Deploy custom TLS secret (`tls_certificate_type = "custom"`)
- Deploy Grafana dashboards (and configure Grafana provider auth from Kubernetes secret)
- Optional RabbitMQ
- PVC creation modules for persistence

## Tech Stack

- **Terraform**: `>= 1.13.0`
- **Providers** (pinned in `providers.tf`):
  - `hashicorp/azurerm`
  - `hashicorp/kubernetes` `2.38.0`
  - `hashicorp/helm` `2.12.1`
  - `alekc/kubectl` `2.1.3`
  - `mrparkers/keycloak` `4.4.0`
  - `hashicorp/template` `2.2.0`
  - `grafana/grafana` `3.22.0`
- **Helm charts**
  - Cosmo Tech API chart from `oci://ghcr.io/cosmo-tech`
  - Bitnami charts (Argo Workflows, MinIO, PostgreSQL, Redis, …)

## Installation

### Prerequisites

- Terraform `>= 1.13.0`
- Azure CLI (`az`)
- Access to the target Kubernetes cluster (`~/.kube/config`)
- Network access to:
  - Azure (remote state backend and resources)
  - OCI registry: `ghcr.io`

### Provider authentication

- Azure provider (`azurerm`) uses `subscription_id`, `client_id`, `client_secret`, `tenant_id` input variables.
- Kubernetes/Helm providers use your local kubeconfig:
  - `config_path = "~/.kube/config"`
  - `config_context = var.cluster_name`
- Grafana provider authenticates against:
  - `https://${var.api_dns_name}/monitoring`
  - credentials are read from the Kubernetes secret `kube-prometheus-stack-grafana` in namespace `cosmotech-monitoring`.

## Usage

### Recommended workflow

1) Configure `terraform.tfvars` (or `terraform.auto.tfvars`) with your tenant values.
2) Run init/plan/apply using the provided scripts (or plain Terraform).
3) Retrieve the rendered summary via Terraform output.

### Using the helper scripts

The root runner calls init + plan:

- `_run-terraform.sh` calls `_run-init.sh <remote-state-key>` then `_run-plan.sh terraform.tfvars`.

If you want to apply, uncomment `./_run-apply.sh` in `_run-terraform.sh`.

## Configuration

### TLS configuration

TLS behavior is driven through `tls_certificate_type` (validated in `variables.global.tf`):

- `none`: no TLS secret is selected
- `let_s_encrypt`: cert-manager module is enabled and the tenant TLS secret comes from `cert_tls_secret_name`
- `custom`: custom TLS secret module is enabled and the tenant TLS secret comes from `custom_tls_secret_name`

## Scripts / Commands

- `_run-terraform.sh`: init + plan + apply
- `_run-init.sh`: Terraform init (Azure backend)
- `_run-plan.sh`: Terraform plan
- `_run-apply.sh`: Terraform apply
- `_export_tfvars.sh`: export Terraform outputs as `TF_VAR_*` environment variables.


## License

See `LICENSE`.

Made with :heart: by Cosmo Tech DevOps team