variable "project_id" {
  description = "Existing Google Cloud project ID."
  type        = string
  validation {
    condition     = length(trimspace(var.project_id)) > 0
    error_message = "Provide a Google Cloud project ID."
  }
}
variable "name" {
  description = "Short prefix for resource names."
  type        = string
  default     = "portfolio"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,14}[a-z0-9]$", var.name))
    error_message = "Use 3–16 lowercase letters, digits or hyphens, beginning with a letter and ending with a letter or digit."
  }
}
variable "zone" {
  description = "Compute Engine zone."
  type        = string
  default     = "us-central1-a"
  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]+-[a-z]$", var.zone))
    error_message = "Provide a zone such as us-central1-a."
  }
}
variable "machine_type" {
  description = "VM machine type."
  type        = string
  default     = "e2-micro"
}
variable "subnet_cidr" {
  description = "Primary IPv4 range for the private subnet."
  type        = string
  default     = "10.42.0.0/24"
  validation {
    condition     = can(cidrnetmask(var.subnet_cidr))
    error_message = "Provide a valid IPv4 CIDR."
  }
}
variable "notification_channels" {
  description = "Existing Cloud Monitoring notification channel resource names."
  type        = list(string)
  default     = []
}
