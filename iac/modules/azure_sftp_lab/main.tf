resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
  numeric = true
}

locals {
  normalized_prefix = lower(replace(var.name_prefix, "-", ""))
  normalized_env    = lower(replace(var.environment, "-", ""))

  resource_group_name = "rg-${local.normalized_prefix}-${local.normalized_env}-${var.location}"
  key_vault_name      = substr("kv-${local.normalized_prefix}-${local.normalized_env}-${random_string.suffix.result}", 0, 24)
  storage_account_name = substr(
    lower(replace("st${local.normalized_prefix}${local.normalized_env}${random_string.suffix.result}", "-", "")),
    0,
    24
  )

  common_tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "terraform"
  })
}

resource "azurerm_resource_group" "this" {
  name     = local.resource_group_name
  location = var.location
  tags     = local.common_tags
}

resource "azurerm_storage_account" "this" {
  name                            = local.storage_account_name
  resource_group_name             = azurerm_resource_group.this.name
  location                        = azurerm_resource_group.this.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  is_hns_enabled                  = true
  sftp_enabled                    = true
  local_user_enabled              = true
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = true
  public_network_access_enabled   = true
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true
  }

  tags = local.common_tags
}

resource "azurerm_storage_data_lake_gen2_filesystem" "this" {
  name               = var.filesystem_name
  storage_account_id = azurerm_storage_account.this.id
}

resource "azurerm_storage_data_lake_gen2_path" "directories" {
  for_each = var.sftp_directories

  storage_account_id = azurerm_storage_account.this.id
  filesystem_name    = azurerm_storage_data_lake_gen2_filesystem.this.name
  path               = each.value
  resource           = "directory"
}

resource "azurerm_key_vault" "this" {
  name                            = local.key_vault_name
  location                        = azurerm_resource_group.this.location
  resource_group_name             = azurerm_resource_group.this.name
  tenant_id                       = var.tenant_id
  sku_name                        = "standard"
  soft_delete_retention_days      = 7
  purge_protection_enabled        = false
  public_network_access_enabled   = true
  enabled_for_template_deployment = false

  network_acls {
    default_action             = length(var.key_vault_allowed_ip_cidrs) > 0 ? "Deny" : "Allow"
    bypass                     = "AzureServices"
    ip_rules                   = var.key_vault_allowed_ip_cidrs
    virtual_network_subnet_ids = []
  }

  tags = local.common_tags
}

resource "azurerm_log_analytics_workspace" "this" {
  count = var.enable_log_analytics ? 1 : 0

  name                = "log-${local.normalized_prefix}-${local.normalized_env}-${var.location}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = var.log_analytics_sku
  retention_in_days   = var.log_analytics_retention_days
  tags                = local.common_tags
}
