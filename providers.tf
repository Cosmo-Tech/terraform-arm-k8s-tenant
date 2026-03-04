terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "2.38.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "2.12.1"
    }
    kubectl = {
      source  = "alekc/kubectl"
      version = "2.1.3"
    }
    keycloak = {
      source  = "mrparkers/keycloak"
      version = "4.4.0"
    }
    template = {
      source  = "hashicorp/template"
      version = "2.2.0"
    }
    grafana = {
      source  = "grafana/grafana"
      version = "3.22.0"
    }
  }
  required_version = ">= 1.13.0"
}

data "kubernetes_secret" "grafana_password" {
  metadata {
    name      = "kube-prometheus-stack-grafana"
    namespace = "cosmotech-monitoring"
  }
}

locals {
  grafana_admin_password = data.kubernetes_secret.grafana_password.data["admin-password"]
}


provider "grafana" {
  url  = "https://${var.api_dns_name}/monitoring"
  auth = "admin:${local.grafana_admin_password}" # This variable should pass a value like: "user:password"
}


terraform {
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
  client_id       = var.client_id
  client_secret   = var.client_secret
  tenant_id       = var.tenant_id
}

provider "kubernetes" {
  config_path = "~/.kube/config"
  config_context = var.cluster_name
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
    config_context = var.cluster_name
  }
}

provider "kubectl" {
  config_path = "~/.kube/config"
}