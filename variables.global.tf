variable "monitoring_namespace" {
  type = string
}
variable "api_dns_name" {
  type = string
}
variable "monitoring_enabled" {
  type = bool
}
variable "tls_certificate_type" {
  type = string
  validation {
    condition     = contains(["none", "let_s_encrypt", "custom"], var.tls_certificate_type)
    error_message = "tls_certificate_type must be one of: none, let_s_encrypt, custom."
  }
}
variable "kubernetes_tenant_namespace" {
  type = string
}
variable "cloud_provider" {
  type = string
}
variable "cluster_name" {
  type = string
}
