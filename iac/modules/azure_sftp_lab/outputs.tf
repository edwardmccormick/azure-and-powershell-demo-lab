output "resource_group_name" {
  description = "Resource group name."
  value       = azurerm_resource_group.this.name
}

output "storage_account_name" {
  description = "Storage account name."
  value       = azurerm_storage_account.this.name
}

output "storage_account_sftp_host" {
  description = "SFTP host endpoint for the storage account."
  value       = "${azurerm_storage_account.this.name}.blob.core.windows.net"
}

output "filesystem_name" {
  description = "ADLS Gen2 filesystem name."
  value       = azurerm_storage_data_lake_gen2_filesystem.this.name
}

output "key_vault_name" {
  description = "Key Vault name."
  value       = azurerm_key_vault.this.name
}

output "log_analytics_workspace_name" {
  description = "Log Analytics workspace name when enabled."
  value       = try(azurerm_log_analytics_workspace.this[0].name, null)
}
