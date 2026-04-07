# Azure and PowerShell Demo Lab

This repository is a small hands-on lab for two related workflows:

* local SFTP-style file generation and transfer practice with Docker Compose
* Azure infrastructure provisioning for an SFTP-oriented storage endpoint using Terraform, with an optional Terragrunt wrapper

The local side is meant to let you learn and demo the file movement workflow without incurring Azure cost. The Azure side is meant to mirror a more enterprise-idiomatic IaC pattern than ad hoc provisioning scripts.

## What is in the repo

Right now the scaffold includes:

* [docker-compose.yml](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\docker-compose.yml) with a PowerShell runner, a file-generator container, an optional local SFTP container, and optional Azurite
* [iac/terraform/main.tf](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\iac\terraform\main.tf) as the Terraform root stack
* [iac/modules/azure_sftp_lab/main.tf](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\iac\modules\azure_sftp_lab\main.tf) as the reusable Azure module
* [iac/live/dev/terragrunt.hcl](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\iac\live\dev\terragrunt.hcl) as an example Terragrunt environment
* [config/lab-config.example.json](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\config\lab-config.example.json) as a placeholder config shape for the later PowerShell scripts

The PowerShell workflow scripts are not implemented yet. This README calls that out where relevant instead of pretending those steps already exist.

## Prerequisites

### Required for local-only work

Install:

1. Docker Desktop with the Compose plugin
2. PowerShell 7 if you want to run host-side commands

Optional:

* OpenSSH client if you want to test the local SFTP endpoint manually from the host

### Required for Azure provisioning

Install:

1. Azure CLI
2. Terraform 1.6 or newer
3. An Azure subscription where you can create a resource group, storage account, and Key Vault

Optional:

* Terragrunt if you want environment wrappers that resemble common enterprise patterns

## Repository layout

Key paths:

* [TODO.md](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\TODO.md)
* [docker-compose.yml](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\docker-compose.yml)
* [iac/terraform](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\iac\terraform)
* [iac/modules/azure_sftp_lab](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\iac\modules\azure_sftp_lab)
* [iac/live/dev](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\iac\live\dev)
* [sample-data](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\sample-data)

## Local workflow

### 1. Start the base containers

From the repo root:

```powershell
docker compose up -d
```

That starts:

* `sftp-client-runner`
* `file-generator`

These two are the always-on local worker containers.

### 2. Start the local SFTP practice endpoint

If you want a fully local SFTP target:

```powershell
docker compose --profile local-sftp up -d
```

This exposes the container on `localhost:2222`.

Current demo credentials:

* username: `demo`
* password: `demo`

The SFTP root is `/upload`, and the intended practice directories under that root are:

* `/upload/inbound`
* `/upload/outbound`
* `/upload/archive`
* `/upload/error`

Those map to the repo folder [sample-data/remote](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\sample-data\remote).

### 3. Optionally start Azurite

If you want the blob emulator as well:

```powershell
docker compose --profile azurite up -d
```

If you want everything:

```powershell
docker compose --profile local-sftp --profile azurite up -d
```

### 4. Open a shell in the PowerShell runner

```powershell
docker compose exec sftp-client-runner pwsh
```

Once inside the container, the repo is mounted at `/workspace`.

Useful locations in the container:

* `/workspace/sample-data/outbound`
* `/workspace/sample-data/inbound`
* `/workspace/sample-data/archive`
* `/workspace/sample-data/error`
* `/workspace/scripts`
* `/workspace/iac`

### 5. Test the local SFTP endpoint manually

If you have the `local-sftp` profile running, you can test from the host:

```powershell
sftp -P 2222 demo@localhost
```

Then create or inspect remote directories manually inside the SFTP session. The later PowerShell scripts will automate this, but that code is not in the repo yet.

### 6. Stop the local environment

```powershell
docker compose down
```

To stop optional services too:

```powershell
docker compose --profile local-sftp --profile azurite down
```

## Azure workflow with Terraform

### What the Terraform scaffold currently creates

The Terraform module currently provisions:

* a resource group
* a storage account with hierarchical namespace enabled
* SFTP enabled on the storage account
* an ADLS Gen2 filesystem
* top-level directories for `inbound`, `outbound`, `archive`, and `error`
* a Key Vault
* an optional Log Analytics workspace

What it does not yet create:

* Azure Storage local users
* Key Vault secrets
* containerized scheduled execution
* the PowerShell transfer scripts

That is intentional. The current scaffold is a stable base layer.

### 1. Authenticate to Azure

Sign in:

```powershell
az login
```

List subscriptions if needed:

```powershell
az account list --output table
```

Set the subscription you want to use:

```powershell
az account set --subscription "<your-subscription-id-or-name>"
```

Capture the subscription and tenant IDs:

```powershell
az account show --query "{subscriptionId:id, tenantId:tenantId}" --output table
```

### 2. Set environment variables for Terraform provider auth

From PowerShell:

```powershell
$env:ARM_SUBSCRIPTION_ID = "<your-subscription-id>"
$env:ARM_TENANT_ID = "<your-tenant-id>"
```

The scaffold also accepts these through `terraform.tfvars`, but exporting them explicitly keeps provider auth behavior obvious.

### 3. Prepare Terraform inputs

Copy the example file:

```powershell
Copy-Item .\iac\terraform\terraform.tfvars.example .\iac\terraform\terraform.tfvars
```

Then edit `iac/terraform/terraform.tfvars` and set values for:

* `subscription_id`
* `tenant_id`
* `location`
* `name_prefix`
* `environment`
* `key_vault_allowed_ip_cidrs`
* optional tags

Important naming note:

* `name_prefix` should stay short because Azure storage account names are limited to 24 lowercase alphanumeric characters

### 4. Initialize Terraform

```powershell
Set-Location .\iac\terraform
terraform init
```

### 5. Review the plan

```powershell
terraform plan
```

Inspect:

* resource group name
* storage account name
* filesystem name
* Key Vault name
* tags

### 6. Apply the environment

```powershell
terraform apply
```

Terraform will print outputs including:

* resource group name
* storage account name
* filesystem name
* Key Vault name
* SFTP host

### 7. Validate the Azure resources

From the host, use the Terraform outputs or the Azure portal to verify:

* the storage account has hierarchical namespace enabled
* SFTP is enabled
* the filesystem exists
* the four top-level directories exist
* the Key Vault exists

### 8. Tear down the environment

When you are done:

```powershell
terraform destroy
```

Run destroy from the same directory and with the same variables you used for apply.

## Azure workflow with Terragrunt

Use Terragrunt if you want a more environment-centric entrypoint.

### 1. Keep the same Azure auth environment variables

You still need:

```powershell
$env:ARM_SUBSCRIPTION_ID = "<your-subscription-id>"
$env:ARM_TENANT_ID = "<your-tenant-id>"
```

### 2. Review the sample Terragrunt configuration

Open [iac/live/dev/terragrunt.hcl](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\iac\live\dev\terragrunt.hcl) and adjust the inputs.

### 3. Initialize and plan with Terragrunt

```powershell
Set-Location .\iac\live\dev
terragrunt init
terragrunt plan
```

### 4. Apply with Terragrunt

```powershell
terragrunt apply
```

### 5. Destroy with Terragrunt

```powershell
terragrunt destroy
```

## Configuration files

The config placeholder is [config/lab-config.example.json](C:\Users\tedmc\IdeaProjects\azure-and-powershell-demo-lab\config\lab-config.example.json).

It is not wired into scripts yet, but it establishes the shape for:

* local directories
* remote directories
* file masks
* Azure metadata
* Key Vault secret names

## Known gaps

This scaffold is intentionally incomplete.

Still to be built:

* the PowerShell scripts in `scripts/`
* Key Vault secret population
* Azure Storage local users for SFTP access
* end-to-end upload and download automation
* tests

## Recommended next steps

1. Implement `scripts/New-SampleAchFile.ps1`
2. Implement `scripts/Send-FilesSftp.ps1`
3. Implement `scripts/Receive-FilesSftp.ps1`
4. Validate `terraform validate`
5. Decide whether to keep direct Terraform, Terragrunt, or both as the main operator path
