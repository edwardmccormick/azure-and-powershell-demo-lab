variable "subscription_id" {
  description = "Azure subscription ID used by the provider."
  type        = string
}

variable "tenant_id" {
  description = "Azure tenant ID used by Key Vault and provider auth."
  type        = string
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "centralus"
}

variable "name_prefix" {
  description = "Short prefix for Azure resource names."
  type        = string
  default     = "achlab"
}

variable "environment" {
  description = "Environment name such as dev, test, or prod."
  type        = string
  default     = "dev"
}

variable "filesystem_name" {
  description = "Name of the ADLS Gen2 filesystem used for SFTP-visible content."
  type        = string
  default     = "sftp"
}

variable "sftp_directories" {
  description = "Top-level directories created in the filesystem."
  type        = set(string)
  default     = ["archive", "error", "inbound", "outbound"]
}

variable "enable_log_analytics" {
  description = "Create a Log Analytics workspace."
  type        = bool
  default     = false
}

variable "log_analytics_sku" {
  description = "SKU for the Log Analytics workspace when enabled."
  type        = string
  default     = "PerGB2018"
}

variable "log_analytics_retention_days" {
  description = "Retention period for Log Analytics data."
  type        = number
  default     = 30
}

variable "key_vault_allowed_ip_cidrs" {
  description = "Optional list of public CIDRs allowed to access the Key Vault."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to all supported resources."
  type        = map(string)
  default = {
    project = "azure-and-powershell-demo-lab"
  }
}
