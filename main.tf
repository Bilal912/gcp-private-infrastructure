locals {
  region = join("-", slice(split("-", var.zone), 0, 2))
  labels = {
    application = "portfolio"
    environment = "demo"
    managed-by  = "terraform"
  }
  services = toset([
    "compute.googleapis.com",
    "iam.googleapis.com",
    "iap.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com"
  ])
}
resource "google_project_service" "api" {
  for_each                   = local.services
  project                    = var.project_id
  service                    = each.value
  disable_on_destroy         = false
  disable_dependent_services = false
}
module "network" {
  source      = "./modules/network"
  name        = var.name
  region      = local.region
  subnet_cidr = var.subnet_cidr
  depends_on  = [google_project_service.api]
}
module "compute" {
  source       = "./modules/compute"
  name         = var.name
  zone         = var.zone
  machine_type = var.machine_type
  network      = module.network.network_self_link
  subnet       = module.network.subnet_self_link
  labels       = local.labels
  project_id   = var.project_id
  depends_on   = [google_project_service.api]
}
resource "google_monitoring_alert_policy" "cpu" {
  display_name          = "${var.name} VM high CPU"
  combiner              = "OR"
  notification_channels = var.notification_channels
  conditions {
    display_name = "CPU utilization above 80 percent"
    condition_threshold {
      filter          = "resource.type = \"gce_instance\" AND metric.type = \"compute.googleapis.com/instance/cpu/utilization\" AND resource.labels.instance_id = \"${module.compute.instance_id}\""
      comparison      = "COMPARISON_GT"
      threshold_value = 0.8
      duration        = "300s"
      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }
      trigger {
        count = 1
      }
    }
  }
  depends_on = [google_project_service.api]
}
