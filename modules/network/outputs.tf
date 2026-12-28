output "network_self_link" {
  value = google_compute_network.this.id
}
output "subnet_self_link" {
  value = google_compute_subnetwork.this.id
}
output "network_name" {
  value = google_compute_network.this.name
}
