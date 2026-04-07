variable "tenant_id" {
  description = "Azure tenant ID for Key Vault."
  type        = string
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
}

variable "name_prefix" {
  description = "Short prefix for resource naming."
  type        = string
}

variable "environment" {
  description = "Environment name such as dev, test, or prod."
  type        = string
}

variable "filesystem_name" {
  description = "Name of the ADLS Gen2 filesystem."
  type        = string
}

variable "sftp_directories" {
  description = "Directories created under the filesystem."
  type        = set(string)
}

variable "enable_log_analytics" {
  description = "Create a Log Analytics workspace."
  type        = bool
}

variable "log_analytics_sku" {
  description = "SKU for the Log Analytics workspace."
  type        = string
}

variable "log_analytics_retention_days" {
  description = "Retention period for Log Analytics."
  type        = number
}

variable "key_vault_allowed_ip_cidrs" {
  description = "Optional list of public CIDRs allowed to access the Key Vault."
  type        = list(string)
}

variable "tags" {
  description = "Tags applied to supported resources."
  type        = map(string)
}
