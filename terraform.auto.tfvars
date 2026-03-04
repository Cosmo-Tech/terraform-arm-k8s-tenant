# kube
cloud_provider                    = "azure"

# global
monitoring_namespace = "cosmotech-monitoring"
monitoring_enabled   = true

# Azure
client_id                 = ""
client_secret             = ""
network_sp_client_secret  = ""
tf_access_key             = ""
tf_container_name         = ""
tf_blob_name_tenant_infra = ""
tf_resource_group_name    = ""
tf_storage_account_name   = ""

# tenant
tenant_sp_client_secret = ""

# cert-manager
cert_cluster_issuer_name = "letsencrypt-prod"
cert_tls_namespace       = "cert-manager"
cert_tls_secret_name     = "letsencrypt-prod"
tls_certificate_type     = "let_s_encrypt"
certificate_cert_content = ""
certificate_key_content  = ""
secret_tls_secret_name   = "custom-tls-secret"

# custom tls
custom_tls_namespace               = "cert-manager"
custom_tls_secret_name             = "custom-tls-secret"
custom_tls_certificate_certificate = ""
custom_tls_certificate_key         = ""

# Cosmotech API
api_deploy                = true
api_version               = "3.3.6"
api_chart_package_version = "3.3.6"
api_version_path          = "v3"
api_helm_chart            = "cosmotech-api-chart"
api_helm_repository       = "oci://ghcr.io/cosmo-tech"
api_helm_release_name     = "cosmotech-api"
api_is_multitenant        = true
api_replicas              = 1
api_ingress_enabled       = true
# NOTE: tfvars cannot reference other variables. This value is computed in `main.tf` locals.
api_identifier_uri        = ""
api_max_file_size         = "100MB"
api_max_request_size      = "100MB"
api_graph_enabled         = true
adx_cluster_uri           = ""
api_acr_login_server_url  = ""
api_acr_login_password    = ""
api_acr_login_server      = ""
api_acr_login_username    = ""
api_adx_ingestion_uri     = ""
api_eventbus_uri          = ""
api_storage_account_key   = ""
api_storage_account_name  = ""
api_identity_provider = {
  code             = "azure"
  authorizationUrl = "https://login.microsoftonline.com/e413b834-8be8-4822-a370-be619545cb49/oauth2/v2.0/authorize"
  tokenUrl         = "https://login.microsoftonline.com/e413b834-8be8-4822-a370-be619545cb49/oauth2/v2.0/token"
  containerScope = {
    # NOTE: computed in `main.tf` locals (tfvars can't interpolate).
    "" = ""
  }
  defaultScopes = {
    # NOTE: computed in `main.tf` locals (tfvars can't interpolate).
    "" = ""
  }
  serverBaseUrl = ""
  tls = {
    enabled = true
  }
}
api_list_apikey_allowed = [{
  name           = ""
  apiKey         = ""
  associatedRole = ""
  securedUris    = []
}]
api_list_authorized_mime_types = [
  "application/zip",
  "application/xml",
  "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
  "application/x-tika-ooxml",
  "text/csv",
  "text/plain",
  "text/x-yaml",
  "application/json",
  "application/gzip",
]
api_auth_provider = "azure"

# argo workflows
argo_deploy                 = true
argo_helm_repo_url          = "https://charts.bitnami.com/bitnami"
argo_helm_chart             = "argo-workflows"
argo_helm_chart_version     = "9.1.6"
argo_s3_endpoint            = ""
argo_s3_bucket_name         = "argo-workflows"
argo_s3_credentials_secret  = ""
argo_s3_username_key        = ""
argo_s3_password_key        = ""
argo_database               = "argo_workflows"
argo_postgresql_secret_name = "postgres-config"
argo_postgres_release_name  = ""

# minio
minio_deploy                = true
minio_helm_repo_url         = "https://charts.bitnami.com/bitnami"
minio_helm_chart            = "minio"
minio_version               = "12.1.3"
minio_argo_access_key       = ""
minio_argo_secret_key       = ""
minio_argo_bucket_name      = "argo-workflows"
minio_argo_persistence_size = "16Gi"
minio_argo_requests_memory  = "2Gi"
minio_existing_pvc_name     = ""
minio_requests_memory       = ""

# postgres
postgresql_deploy                        = true
postgresql_persistence_size              = "8Gi"
postgresql_version                       = "11.6.12"
postgresql_helm_repo_url                 = "https://charts.bitnami.com/bitnami"
postgresql_helm_chart                    = "postgresql"
postgresql_cosmotech_api_reader_username = "cosmotech_api_reader"
postgresql_cosmotech_api_writer_username = "cosmotech_api_writer"
postgresql_cosmotech_api_admin_username  = "cosmotech_api_admin"
postgresql_initdb_secret_name            = "postgres-initdb"
postgresql_argo_user                     = "argo"
postgresql_secret_name                   = "postgres-config"
postgresql_argo_database                 = "argo_workflows"
postgresql_existing_pvc_name             = ""
postgresql_secrets_config_create         = false
postgresql_port                          = 5432

# rabbitmq
rabbitmq_deploy             = false
rabbitmq_helm_repo_url      = "https://charts.bitnami.com/bitnami"
rabbitmq_helm_chart         = "rabbitmq"
rabbitmq_helm_chart_version = "13.0.3"
rabbitmq_helm_release_name  = "rabbitmq"
rabbitmq_listener_username  = "cosmotech_api_listener"
rabbitmq_sender_username    = "cosmotech_run_sender"
rabbitmq_persistence_size   = "8Gi"
rabbitmq_namespace          = ""
create_rabbitmq_secret      = false

# redis
redis_deploy                    = true
redis_admin_password            = ""
redis_port                      = 6379
redis_helm_repo_url             = "https://charts.bitnami.com/bitnami"
redis_helm_release_name         = "cosmotechredis"
redis_chart_version             = "17.8.0"
redis_helm_chart_name           = "redis"
redis_cosmotech_version         = "1.0.12"
redis_persistence_size          = "32Gi"
redis_master_existing_pvc_name  = ""
redis_replica_existing_pvc_name = ""
first_tenant_in_cluster         = true
redis_pvc_storage_class_name    = ""
redis_resources = {
  limits = {
    cpu    = "2000m"
    memory = "16Gi"
  }
  requests = {
    cpu    = "1000m"
    memory = "8Gi"
  }
}

# grafana dashboard 
dashboard_redis_auth_user = "default"
postgresql_db             = "argo_workflows"
dashboard_deploy = true
postgresql_auth_user = "postgres"

# pvc redis
pvc_redis_deploy             = true
pvc_redis_storage_gbi        = "32Gi"
pvc_redis_storage_class_name = "cosmotech-retain"
pvc_redis_storage_accessmode = "ReadWriteOnce"
pvc_redis_disk_master_name   = ""
pvc_redis_disk_replica_name  = ""

# pvc postgres
pvc_postgres_deploy             = true
pvc_postgres_storage_gbi        = "32Gi"
pvc_postgres_storage_class_name = "cosmotech-retain"
pvc_postgres_storage_accessmode = "ReadWriteOnce"
pvc_postgres_disk_name          = ""


# pvc minio
pvc_minio_deploy             = true
pvc_minio_storage_class_name = "cosmotech-retain"
pvc_minio_storage_gbi        = "32Gi"
pvc_minio_storage_accessmode = "ReadWriteOnce"
pvc_minio_disk_name          = ""