output "resource_group_name" {
  description = "Resource group name."
  value       = module.azure_sftp_lab.resource_group_name
}

output "storage_account_name" {
  description = "Storage account name."
  value       = module.azure_sftp_lab.storage_account_name
}

output "storage_account_sftp_host" {
  description = "SFTP host for the storage account."
  value       = module.azure_sftp_lab.storage_account_sftp_host
}

output "filesystem_name" {
  description = "ADLS Gen2 filesystem name."
  value       = module.azure_sftp_lab.filesystem_name
}

output "key_vault_name" {
  description = "Key Vault name."
  value       = module.azure_sftp_lab.key_vault_name
}

output "log_analytics_workspace_name" {
  description = "Log Analytics workspace name when enabled."
  value       = module.azure_sftp_lab.log_analytics_workspace_name
}
