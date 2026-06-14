# Project State Document

## 1. Current Project Goal

The objective of this project is to construct a secure, end-to-end hybrid cloud migration pipeline that replicates an on-premises virtual machine from a local hypervisor into AWS using Infrastructure as Code and Configuration Management. This sandbox architecture validates seamless block-level workload mobility while enforcing programmatic security baselines post-transformation.

---

## 2. Architecture & Tech Stack

* **On-Premises Hypervisor Node:** Proxmox VE (Simulating corporate edge data center infrastructure)
* **Source Guest Operating System:** Ubuntu Server 22.04 LTS (Optimized for native AWS kernel compatibility)
* **Target Cloud Ingestion Plane:** AWS Application Migration Service (MGN)
* **Target Cloud Networking Scaffold:** AWS VPC Infrastructure deployed via **Terraform (HCL)**
* **Post-Migration Configuration Management:** **Automation Bootstrap Engine** (Shell Scripts)
* **Local Management Suite:** Windows CLI / PowerShell, Git Bash, WSL2 (Ubuntu), Visual Studio Code

---

## 3. Implemented Features

* **Target Landing Zone Provisioning:** Programmatically deployed an isolated AWS VPC, including custom subnets (public staging), Internet Gateway routing structures, and restrictive Security Groups (ingress rules mapped strictly for required administrative and replication endpoints) via Terraform.
* **Segregated Identity Architecture:** Implemented strict Principle of Least Privilege across identity planes using programmatic-only (non-console) IAM service groups:
* `Cloud-Infrastructure-Engineers` (Terraform workspace constraints)
* `OnPrem-Migration-Agents` (`AWSApplicationMigrationAgentInstallationPolicy` least-privilege boundary)


* **Replication Agent Injection:** Successfully compiled and attached the AWS MGN replication driver natively into the local Proxmox guest filesystem layer, initiating an authenticated, TLS-encrypted block stream over outbound replication ports.
* **Data Consistency & Checksum Validation:** Handled an asynchronous data plane disconnection state; executed an automated AWS block-level rescan pass to guarantee absolute data synchronization without block drift.
* **Workload Virtual Image Conversion:** Triggered the migration engine to compile disk snapshots into a bootable cloud image and initialized the production compute host instance.
* **Out-of-Band Automation Bootstrap Injection:** Successfully injected and executed a programmatic system post-migration hardening baseline via custom **EC2 User Data (Launch Template Version Override)**. This natively shifted the posture from an active over-the-network push configuration model to an automated, in-guest bootstrap execution layer at first boot.
* **Out-of-Band Control-Plane Lifecycle Teardown:** Handled an asynchronous decoupling state driven by manual instance termination constraints in EC2. Executed a clean manual teardown of the ephemeral data-streaming interfaces, released provisioned Elastic IP allocations to prevent ongoing idle-resource billing, and cleanly terminated the managed Replication Server appliance directly via native EC2 target overrides.

---

## 4. Active Work-in-Progress

* **Portfolio Optimization & GitHub Synchronization:** Establishing a local `.gitignore` matrix to isolate active environment configuration definitions, keys inside WSL2 planes, and local project notes from public version control tracking. Preparing to stage, commit, and push the repository branches to showcase production readiness.

---

## 5. Upcoming Backlog

* **Post-Mortem Interview Matrix Alignment:** Drafting the core architectural summary talking points mapping LVM resizing, environment variable stripping, isolated networking topologies, and asynchronous API mutations directly to target role engineering expectations.

---

## 6. Known Blockers/Bugs (Resolved Technical Debt)

* *Resolved:* **Ubuntu LVM Default Partition Cap.** Fixed an issue where the Ubuntu installer allocated only 50% of the virtual disk to the active root mount. Resolved dynamically via native LVM storage resizing tools (`lvextend` and `resize2fs`).
* *Resolved:* **Sudo Env-Var Filtering.** Addressed an environment configuration block where restrictive local `sudoers` security logic stripped out custom temporary processing directories (`TMPDIR`). Resolved by utilizing a persistent interactive root console shell (`sudo -i`).
* *Resolved:* **Kernel Driver Mismatch (Ubuntu 24.04).** Bypassed an agent compilation exception driven by incompatible bleeding-edge Linux kernels by executing a structural pivot to a stable enterprise-standard Ubuntu 22.04 LTS baseline.
* *Resolved:* **Isolated Target Egress Posture.** Resolved an issue where the target instance booted without a public routing point due to the underlying secure VPC definition. Fixed by attaching a dedicated Elastic IP directly to the workload to bridge configuration verification requirements.
* *Resolved:* **AWS MGN State Machine Asynchronous Disconnect.** Addressed a total workspace unmapping drop in AWS MGN driven by terminating the cutover instance via the EC2 control plane. Mitigated through manual resource discovery, Elastic IP release pipelines, and manual out-of-band replication server environment cleanup.

---

## 7. Code Impact & State Tracking

* **New Files Created:** Local storage of modified playbook logic and localized workspace execution backups within secure local staging directories.
* **State/Database Changes:** Complete teardown of cloud-side infrastructure variables within the active AWS profile state. The compute instance, the MGN Replication Server, and the static public Elastic IP allocations have been dynamically purged and returned to the regional availability pool. Zero ongoing infrastructure costs are running against the root account boundary.

---

# Draft: Temporary GitHub README

```markdown
# Automated Enterprise Hybrid Cloud Migration Pipeline

An end-to-end infrastructure pipeline demonstrating the automated migration of a secure on-premises hypervisor workload into an AWS cloud-native environment.

## Project Highlights
* **Infrastructure as Code:** Leverages Terraform to dynamically provision secure AWS VPC landing zones, establishing explicit ingress parameters and network segmentation topologies.
* **Least-Privilege Secret Management:** Implements automated agent-based migrations utilizing decoupled, programmatic-only IAM credentials, strictly separating the infrastructure management control plane from the data replication plane.
* **Out-of-Band Bootstrap Hardening:** Integrates explicit cloud-init / EC2 User Data script hooks embedded into versioned EC2 Launch Templates to programmatically execute system optimizations, compliance parameters, and core service validation directly at initialization without requiring public network exposure.

```