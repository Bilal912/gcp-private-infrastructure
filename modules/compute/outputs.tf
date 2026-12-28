output "instance_name" {
  value = google_compute_instance.this.name
}
output "instance_id" {
  value = google_compute_instance.this.instance_id
}
output "private_ip" {
  value = google_compute_instance.this.network_interface[0].network_ip
}
