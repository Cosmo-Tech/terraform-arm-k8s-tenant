resource "kubernetes_persistent_volume_claim" "redis_master" {
  metadata {
    name      = "pvc-disk-redis-master-${var.kubernetes_tenant_namespace}"
    namespace = var.kubernetes_tenant_namespace
  }
  spec {
    access_modes       = [var.pvc_redis_storage_accessmode]
    storage_class_name = var.pvc_redis_storage_class_name
    resources {
      requests = {
        storage = var.pvc_redis_storage_gbi
      }
    }
    volume_name = "pv-disk-redis-master-${var.kubernetes_tenant_namespace}"
  }
}

resource "kubernetes_persistent_volume_claim" "redis_replicas" {
  metadata {
    name      = "pvc-disk-redis-replica-${var.kubernetes_tenant_namespace}"
    namespace = var.kubernetes_tenant_namespace
  }
  spec {
    access_modes       = [var.pvc_redis_storage_accessmode]
    storage_class_name = var.pvc_redis_storage_class_name
    resources {
      requests = {
        storage = var.pvc_redis_storage_gbi
      }
    }
    volume_name = "pv-disk-redis-replica-${var.kubernetes_tenant_namespace}"
  }
}
