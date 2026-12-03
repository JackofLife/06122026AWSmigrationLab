# Automated Hybrid Cloud Migration & Out-of-Band Hardening Pipeline

An end-to-end infrastructure migration pipeline demonstrating the automated replication, conversion, and zero-trust security hardening of an on-premises Linux workload into an isolated AWS cloud-native environment.

## 📋 Executive Summary
This project simulates an enterprise "lift-and-shift" hybrid cloud migration from a local hypervisor into an isolated Amazon Web Services (AWS) Virtual Private Cloud (VPC). To maintain a strict zero-trust network posture without exposing administrative SSH ports (`TCP/22`) to the public internet, the architecture shifts away from traditional network-push configuration management to an **immutable, out-of-band pull model**. System optimizations, web service deployments, and OpenSSH hardening rules execute natively at the kernel level upon first boot via versioned EC2 Launch Templates.

---

## 🏗️ Architecture & Tech Stack
* **Source Hypervisor:** Proxmox VE (Simulating on-premises edge infrastructure)
* **Source Guest OS:** Ubuntu Server 22.04 LTS
* **Cloud Ingestion Engine:** AWS Application Migration Service (MGN)
* **Infrastructure as Code (IaC):** Terraform (HCL) for VPC, subnet segmentation, and restrictive security group provisioning
* **In-Guest Configuration & Hardening:** EC2 User Data (`cloud-init` Bash bootstrap scripts)
* **Identity & Access Management (IAM):** Decoupled, least-privilege programmatic service accounts

---

## 🛠️ Key Architectural Implementations

### 1. Segregated Identity & Least-Privilege Access
* Strictly separated infrastructure provisioning permissions (`Cloud-Infrastructure-Engineers`) from data replication permissions (`OnPrem-Migration-Agents` scoped to `AWSApplicationMigrationAgentInstallationPolicy`).
* Utilized programmatic-only credentials for the local replication driver, initiating an encrypted block-level WAN stream over outbound replication ports (`TCP/443` and `TCP/1500`).

### 2. Zero-Ingress Out-of-Band Automation (The "Pull" Model)
* **The Challenge:** Target compute instances provisioned into isolated, non-routable private subnets block inbound remote configuration tools (such as Ansible over SSH) to minimize the external attack surface.
* **The Solution:** Embedded a post-migration hardening payload directly into versioned **EC2 Launch Templates** via User Data. Upon block conversion and hypervisor initialization, the instance natively executes baseline package upgrades, validates web service availability (`apache2`), and enforces OpenSSH security boundaries (disabling root login and password authentication) internally before network exposure.

### 3. Storage & Filesystem Optimization
* Dynamically expanded default Logical Volume Manager (LVM) partitions (`lvextend` / `resize2fs`) on the source guest to utilize 100% of allocated virtual disk capacity prior to replication.
* Purged ephemeral package caches and volatile temporary directories before agent initialization to minimize dirty block hashing and accelerate initial WAN synchronization.

---

## 🧠 Engineering Challenges & Lessons Learned

* **Kernel Driver Compatibility:** Encountered agent compilation failures on bleeding-edge Linux kernels (Ubuntu 24.04); resolved by standardizing the source workload on a supported enterprise LTS kernel baseline (Ubuntu 22.04 LTS).
* **Asynchronous Control-Plane State Management:** Observed how manual out-of-band terminations of target EC2 compute nodes decouple the AWS MGN state machine. Documented and executed manual lifecycle teardowns—releasing orphaned Elastic IPs and terminating staging replication appliances directly via the EC2 control plane—to prevent infrastructure drift and idle-resource billing.
* **Environment Variable Sanitization in Privileged Shells:** Mitigated local `sudoers` security policies that stripped temporary directory variables (`TMPDIR`) during agent compilation by executing installations within persistent interactive root shells (`sudo -i`).

---

## 🚀 Pipeline Lifecycle Flow
1. **Provision:** Deploy isolated target VPC, routing tables, and security groups via Terraform.
2. **Ingest:** Install the AWS MGN replication driver on the on-premises Proxmox VM and stream block-level snapshots to AWS.
3. **Bootstrap:** Configure EC2 Launch Template overrides containing the post-migration User Data hardening script.
4. **Cutover:** Promote the synchronized replication volume to a live `c5.large` compute instance, triggering automated in-guest hardening at first boot.
5. **Decommission:** Finalize cutover and tear down ephemeral staging replication resources to optimize cloud spend.
