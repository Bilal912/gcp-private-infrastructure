mock_provider "google" {}
variables {
  project_id = "portfolio-demo-12345"
  name       = "portfolio"
}
run "private_network_plan" {
  command = plan
  assert {
    condition     = output.instance_name == "portfolio-vm"
    error_message = "The VM name should use the configured prefix."
  }
  assert {
    condition     = output.network_name == "portfolio-vpc"
    error_message = "The network name should use the configured prefix."
  }
  assert {
    condition     = output.region == "us-central1"
    error_message = "The region should be derived from the zone."
  }
}
