locals {
  # Select the TLS secret consistently with tls_certificate_type:
  # - let_s_encrypt -> secret created/managed via cert-manager
  # - custom        -> pre-provisioned secret created by create-secret-tls module
  # - none          -> no TLS secret
  tls_secret_name = (
    var.tls_certificate_type == "let_s_encrypt" ? var.cert_tls_secret_name :
    var.tls_certificate_type == "custom" ? var.custom_tls_secret_name :
    ""
  )
  minio_endpoint  = var.minio_deploy ? "${module.create-minio.0.out_minio_release_name}.${var.kubernetes_tenant_namespace}.svc.cluster.local:9000" : ""

  # Grafana dashboard needs to talk to Postgres.
  grafana_postgresql_auth_user = var.postgresql_deploy ? module.create-postgresql-db.0.out_postgres_admin_username : var.postgresql_auth_user
  grafana_postgresql_auth_password = var.postgresql_deploy ? module.create-postgresql-db.0.out_postgres_admin_password : ""

  # tfvars files can't interpolate variables, so we compute API identity bits here.
  api_identifier_uri_computed = "${var.api_dns_name}/${var.kubernetes_tenant_namespace}"
  api_identity_provider_computed = merge(
    var.api_identity_provider,
    {
      containerScope = merge(
        try(var.api_identity_provider.containerScope, {}),
        {
          "[https://${var.api_dns_name}/${var.kubernetes_tenant_namespace}/.default]" = "${var.kubernetes_tenant_namespace} scopes"
        }
      )
      defaultScopes = merge(
        try(var.api_identity_provider.defaultScopes, {}),
        {
          "[https://${var.api_dns_name}/${var.kubernetes_tenant_namespace}/platform]" = "${var.kubernetes_tenant_namespace} scopes"
        }
      )
    }
  )
}

data "terraform_remote_state" "tenant_infra" {
  backend = "azurerm"

  config = {
    resource_group_name  = var.tf_resource_group_name
    storage_account_name = var.tf_storage_account_name
    container_name       = var.tf_container_name
    key                  = var.tf_blob_name_tenant_infra
    access_key           = var.tf_access_key
  }
}

data "template_file" "summary" {
  template = file("${path.module}/summary.tpl.md")
  vars = {
    subscription_id      = data.terraform_remote_state.tenant_infra.outputs.out_subscription_id
    azure_resource_group = data.terraform_remote_state.tenant_infra.outputs.out_tenant_resource_group
    azure_location       = data.terraform_remote_state.tenant_infra.outputs.out_azure_resource_location

    acr_login_server = data.terraform_remote_state.tenant_infra.outputs.out_acr_login_server
    rabbitmq_deploy  = var.rabbitmq_deploy
    adx_cluster_name = data.terraform_remote_state.tenant_infra.outputs.out_adx_cluster_name
    adx_cluster_uri  = data.terraform_remote_state.tenant_infra.outputs.out_adx_cluster_uri
    storage_name     = data.terraform_remote_state.tenant_infra.outputs.out_azure_storage_account_name

    argo_workflows_deploy   = var.argo_deploy
    argo_workflows_version  = var.argo_helm_chart_version
    minio_deploy            = var.minio_deploy
    minio_version           = var.minio_version
    postgresql_deploy       = var.postgresql_deploy
    postgresql_version      = var.postgresql_version
    api_deploy              = var.api_deploy
    api_version             = var.api_version
    api_url                 = data.terraform_remote_state.tenant_infra.outputs.out_api_cosmo_url
    redis_deploy            = var.redis_deploy
    redis_version           = var.redis_chart_version

    babylon_sp_name       = data.terraform_remote_state.tenant_infra.outputs.out_babylon_sp_name
    babylon_sp_client_id  = data.terraform_remote_state.tenant_infra.outputs.out_babylon_sp_client_id
    platform_sp_name      = data.terraform_remote_state.tenant_infra.outputs.out_platform_sp_name
    platform_sp_client_id = data.terraform_remote_state.tenant_infra.outputs.out_tenant_sp_client_id
    platform_sp_object_id = data.terraform_remote_state.tenant_infra.outputs.out_tenant_sp_object_id
    swagger_sp_name       = data.terraform_remote_state.tenant_infra.outputs.out_swagger_sp_name
    swagger_sp_client_id  = data.terraform_remote_state.tenant_infra.outputs.out_swagger_sp_client_id
  }
}
