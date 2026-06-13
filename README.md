# Automated Enterprise Hybrid Cloud Migration Pipeline

An end-to-end infrastructure pipeline demonstrating the automated migration of a secure on-premises hypervisor workload into an AWS cloud-native environment.

## Project Highlights
* **Infrastructure as Code:** Leverages Terraform to dynamically provision highly secure AWS VPC landing zones, establishing strict ingress parameters and network segmentation topologies.
* **Least-Privilege Secret Management:** Implements automated agent-based migrations utilizing decoupled, programmatic-only IAM credentials, strictly separating the infrastructure management control plane from the data replication plane.
* **Automated Security Hardening:** Integrates Ansible configuration management playbooks to programmatically execute compliance audits and post-migration security optimizations directly upon workload cutover.
