# TODO.md - Azure + PowerShell SFTP Homelab

## Goal

Build a small homelab that teaches:

* PowerShell automation
* Azure resource provisioning with Terraform
* Terragrunt-oriented environment orchestration
* SFTP-style file movement workflows
* Sending and receiving ACH-like flat files (`.ach`) and XML/text payloads
* Secret handling with Azure Key Vault
* Basic operational checks, retries, and validation

This lab should mimic a realistic enterprise workflow:

* A local system generates outbound files and polls for inbound files.
* An Azure-hosted endpoint receives files over SFTP.
* PowerShell scripts upload, download, validate, archive, and log file transfers.
* Secrets are stored in Key Vault rather than hardcoded in scripts.
* Infrastructure is declared in Terraform modules and optionally orchestrated with Terragrunt.

---

## Current Direction

We are intentionally shifting away from Azure CLI driven provisioning as the primary IaC path.

Preferred provisioning stack:

1. Terraform for reusable Azure modules
2. Terragrunt for environment composition and inputs where helpful
3. Azure CLI only for authentication, subscription selection, and spot validation
4. PowerShell for file workflow automation, not for core infrastructure creation

This better matches common enterprise delivery patterns and makes the project more portable to CI/CD.

---

## Target Architecture

### Local side

Run via Docker Compose:

1. `sftp-client-runner`

   * PowerShell container
   * Runs upload/download scripts
   * Reads config from environment variables or mounted config files
   * Uses env vars locally and Key Vault in Azure-backed scenarios

2. `file-generator`

   * Simple container that creates sample `.ach`, `.txt`, and `.xml` files
   * Drops files into a shared local volume

3. `local-sftp-server` optional profile

   * Practice endpoint for fully local testing before Azure
   * Lets us validate connectivity and file movement without cloud costs

4. `azurite` optional profile

   * Emulator for blob-style experimentation
   * Useful for storage exploration, but not a replacement for Azure SFTP

### Azure side

Provision with Terraform, with Terragrunt as an optional wrapper:

1. Resource Group
2. Storage Account with Hierarchical Namespace enabled
3. SFTP enabled on Blob Storage
4. ADLS Gen2 filesystem for SFTP content
5. Directories for `inbound`, `outbound`, `archive`, and `error`
6. Azure Key Vault
7. Optional Log Analytics workspace
8. Later: local SFTP users, secrets, and scheduled execution targets

---

## Suggested Repository Layout

```text
azure-and-powershell-demo-lab/
  README.md
  TODO.md
  docker-compose.yml
  .env.example
  .gitignore
  /config
    lab-config.example.json
  /iac
    /modules
      /azure_sftp_lab
        main.tf
        variables.tf
        outputs.tf
        versions.tf
    /terraform
      main.tf
      providers.tf
      variables.tf
      outputs.tf
      terraform.tfvars.example
      versions.tf
    /live
      /dev
        terragrunt.hcl
  /scripts
    Get-KeyVaultSecrets.ps1
    New-SampleAchFile.ps1
    Send-FilesSftp.ps1
    Receive-FilesSftp.ps1
    Validate-FileNaming.ps1
    Validate-FileContent.ps1
    Archive-TransferredFiles.ps1
    Write-TransferLog.ps1
    Invoke-EndToEndDemo.ps1
  /sample-data
    outbound/
    inbound/
    archive/
    error/
    remote/
      inbound/
      outbound/
      archive/
      error/
  /tests
    smoke-tests.ps1
```

---

## Learning Objectives

Codex should implement examples that teach:

1. Terraform and Terragrunt patterns

   * Root module and reusable child module separation
   * Environment-specific inputs
   * Outputs for downstream automation
   * Safe plan/apply/destroy workflows

2. Azure provisioning with IaC

   * Create resource group
   * Create storage account
   * Enable hierarchical namespace
   * Enable SFTP
   * Create filesystem and directories
   * Create Key Vault
   * Optionally add Log Analytics

3. PowerShell scripting patterns

   * Parameterized scripts
   * Structured logging
   * Error handling with `try/catch`
   * Retry logic
   * Config-driven workflows
   * Exit codes for CI/CD friendliness

4. File transfer workflows

   * Upload local files to Azure SFTP
   * Download Azure-hosted files to local processing folder
   * Move processed files to archive
   * Move bad files to error folder
   * Verify checksums, file sizes, and naming conventions

5. Operational habits

   * Use timestamps in filenames
   * Use distinct directories for inbound, outbound, archive, and error
   * Avoid overwriting files silently
   * Log transfer attempts and outcomes
   * Keep secrets out of source control

---

## Azure Design Decisions

### Preferred cloud endpoint

Use Azure Blob Storage SFTP as the primary Azure endpoint.

Reasoning:

* Closer to modern Azure-native practice than standing up a VM only to host SFTP
* Gives experience with storage accounts, SFTP enablement, and filesystem-oriented access patterns
* Simpler and cheaper than a VM-based SFTP server for a lab

### Directory model

Create these top-level directories in the SFTP-visible filesystem:

* `/inbound`
* `/outbound`
* `/archive`
* `/error`

### User model

Near-term MVP:

* Start with infrastructure that supports the filesystem and directories
* Use local practice credentials for the compose-based SFTP container
* Add Azure Storage local users after the base Terraform flow is stable

Target state:

* `partnersend` can upload to `/inbound`
* `partnerrecv` can read from `/outbound`
* Optional `opsadmin` has broader read/write access for troubleshooting

---

## Local Design Decisions

### PowerShell container

Use a PowerShell container as the automation host. It should:

* Mount a working directory from the local machine
* Run scripts on demand
* Mount `scripts`, `config`, `sample-data`, and `iac`
* Prefer standard CLI tools and PowerShell-native logic over one-off ad hoc shell commands

### Local file generator

Generate mock ACH, text, and XML files such as:

* `payments_yyyyMMdd_HHmmss.ach`
* `returns_yyyyMMdd_HHmmss.txt`
* `partner_status_yyyyMMdd_HHmmss.xml`

Content does not need to be bank-valid initially. Simple line-based placeholder content is sufficient.

---

## MVP Build Plan

### Phase 1 - fully local

* [x] Create Docker Compose project
* [x] Add PowerShell runner container
* [x] Add file generator container
* [x] Add optional local SFTP server container
* [ ] Create sample outbound files
* [ ] Upload and download files locally using PowerShell
* [ ] Add logging and archive/error handling

### Phase 2 - Azure provisioning with Terraform

* [x] Scaffold Terraform root configuration
* [x] Scaffold reusable Terraform module
* [x] Scaffold Terragrunt example environment
* [ ] Add Terraform variables for naming and tagging strategy refinement
* [ ] Add Azure Storage local user resources if provider support is stable for the selected version
* [ ] Add secrets population workflow for Key Vault
* [ ] Document all outputs and post-apply steps

### Phase 3 - Azure-backed transfer workflow

* [ ] Update PowerShell scripts to pull secrets from Key Vault
* [ ] Upload local files to Azure SFTP
* [ ] Download files from Azure SFTP
* [ ] Archive successfully processed files
* [ ] Route failures to error path
* [ ] Add idempotency guardrails so files are not reprocessed accidentally

### Phase 4 - realism and automation

* [ ] Add filename validation rules
* [ ] Add basic file-content validation
* [ ] Add manifest or checksum file support
* [ ] Add scheduled job execution
* [ ] Add structured JSON logs
* [ ] Add smoke-test script
* [ ] Add teardown workflow

---

## Definition of Done

The lab is complete when:

* A new environment can be provisioned from Terraform
* Terragrunt can apply at least one named environment cleanly
* Local containers can generate and process sample files
* PowerShell can upload and download files to and from Azure SFTP
* Secrets are pulled from Key Vault
* Success and failure outcomes are logged clearly
* The environment can be torn down cleanly

---

## Next Tasks

1. Create the initial PowerShell scripts under `scripts/`
2. Add `.env.example` for local compose defaults
3. Add `config/lab-config.example.json`
4. Test `terraform init` and `terraform validate`
5. Test `terragrunt init` and `terragrunt plan`
6. Add local-only smoke steps for compose and SFTP practice
7. Add Azure apply and destroy walkthroughs to the README

---

## Notes for Codex

Favor:

* readable PowerShell
* parameterized scripts
* clear comments
* explicit error handling
* reusable Terraform modules
* Terragrunt patterns that stay simple
* easy local testing without requiring immediate Azure deployment

Avoid:

* hardcoded secrets
* giant monolithic scripts
* magic constants without explanation
* committing `.tfstate`
* assuming Windows-only paths unless documented
