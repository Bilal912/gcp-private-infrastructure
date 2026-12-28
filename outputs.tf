output "network_name" {
  value = module.network.network_name
}
output "instance_name" {
  value = module.compute.instance_name
}
output "instance_private_ip" {
  value = module.compute.private_ip
}
output "region" {
  value = local.region
}
output "iap_ssh_command" {
  value = "gcloud compute ssh ${module.compute.instance_name} --project=${var.project_id} --zone=${var.zone} --tunnel-through-iap"
}
