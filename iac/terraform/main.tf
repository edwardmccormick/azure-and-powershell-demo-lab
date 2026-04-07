module "azure_sftp_lab" {
  source = "../modules/azure_sftp_lab"

  tenant_id                    = var.tenant_id
  location                     = var.location
  name_prefix                  = var.name_prefix
  environment                  = var.environment
  filesystem_name              = var.filesystem_name
  sftp_directories             = var.sftp_directories
  enable_log_analytics         = var.enable_log_analytics
  log_analytics_sku            = var.log_analytics_sku
  log_analytics_retention_days = var.log_analytics_retention_days
  key_vault_allowed_ip_cidrs   = var.key_vault_allowed_ip_cidrs
  tags                         = var.tags
}
