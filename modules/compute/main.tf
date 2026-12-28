variable "name" {
  type = string
}
variable "zone" {
  type = string
}
variable "machine_type" {
  type = string
}
variable "network" {
  type = string
}
variable "subnet" {
  type = string
}
variable "labels" {
  type = map(string)
}
variable "project_id" {
  type = string
}
resource "google_service_account" "vm" {
  account_id   = "${var.name}-vm"
  display_name = "Portfolio VM service account"
}
resource "google_project_iam_member" "logs" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.vm.email}"
}
resource "google_project_iam_member" "metrics" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.vm.email}"
}
resource "google_compute_instance" "this" {
  name                      = "${var.name}-vm"
  zone                      = var.zone
  machine_type              = var.machine_type
  allow_stopping_for_update = true
  tags                      = ["${var.name}-iap"]
  labels                    = var.labels
  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      size  = 20
      type  = "pd-balanced"
    }
  }
  network_interface {
    network    = var.network
    subnetwork = var.subnet
    # No access_config block means no external IP address.
  }
  metadata = {
    enable-oslogin         = "TRUE"
    block-project-ssh-keys = "TRUE"
  }
  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }
  service_account {
    email  = google_service_account.vm.email
    scopes = ["cloud-platform"]
  }
  depends_on = [google_project_iam_member.logs, google_project_iam_member.metrics]
}
