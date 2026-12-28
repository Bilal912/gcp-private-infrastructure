# GCP Private Infrastructure

A modular Terraform example for a private Linux VM on Google Cloud. It demonstrates network isolation, administrative access through IAP, outbound connectivity through Cloud NAT and a CPU alert policy.

## Architecture

```mermaid
flowchart TD
  Admin[Administrator] --> IAP[Identity-Aware Proxy]
  IAP --> FW[IAP SSH firewall rule]
  subgraph VPC[Custom VPC]
    FW --> VM[Private Ubuntu VM]
    VM --> NAT[Cloud NAT]
  end
  NAT --> Internet[Outbound internet]
  VM --> Metrics[Cloud Monitoring]
```

The VM has no external IP. The ingress rule permits TCP 22 from the IAP IPv4 range to the tagged VM. Cloud NAT provides outbound internet access. OS Login is enabled.

## What is included

| Component | Purpose |
|---|---|
| Network module | Custom VPC, private subnet, IAP SSH firewall, Cloud Router and NAT |
| Compute module | Shielded Ubuntu VM, dedicated service account and logging/metrics roles |
| Monitoring | CPU utilization alert policy with optional notification channels |
| CI | Formatting, initialization, validation and mock Terraform tests |

## Prerequisites

- Terraform 1.7 or later and the Google Cloud CLI
- An existing GCP project with billing enabled
- Permissions to enable APIs and create networking, VM, service account, IAM and monitoring resources

Enabling APIs and creating a VM, NAT gateway and related resources can incur charges. Review the plan and your organization's policies before applying. This example does not create a GCP project or grant access to administrators.

## Quick start

Authenticate with Application Default Credentials using your organization's approved method. For local development, one option is `gcloud auth application-default login`.

```sh
cp terraform.tfvars.example terraform.tfvars
# Set project_id to your own project.
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=review.tfplan
```

Review the plan and estimated costs. Applying creates billable resources and requires explicit operator approval.

```sh
terraform apply review.tfplan
terraform output iap_ssh_command
```

To connect, the operator needs IAP tunnel access and appropriate OS Login permissions. See the Google documentation for the required roles and any organization restrictions. Configure existing notification channel resource names in `notification_channels` if alerts should notify people. Without channels the policy has no notification destination.

## Testing

```sh
terraform init -backend=false
terraform test
```

Tests use the Google mock provider and do not create cloud resources. Provider installation still requires network access. CI runs the same checks without cloud credentials.

## State and cleanup

For team use, configure a protected remote backend with restricted IAM, versioning and appropriate state locking before deployment. State and plan files may contain sensitive information. They are excluded from Git.

When finished, review `terraform plan -destroy` and run `terraform destroy` only after confirming the resources can be removed. Enabled project APIs are intentionally left enabled.

## References

- [Google Cloud NAT example](https://cloud.google.com/nat/docs/gce-example)
- [IAP TCP forwarding](https://cloud.google.com/iap/docs/using-tcp-forwarding)
- [Google Terraform provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
