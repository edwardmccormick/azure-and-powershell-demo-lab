terraform {
  source = "../../terraform"
}

inputs = {
  subscription_id = get_env("ARM_SUBSCRIPTION_ID")
  tenant_id       = get_env("ARM_TENANT_ID")
  location        = "centralus"
  name_prefix     = "achlab"
  environment     = "dev"

  enable_log_analytics = false

  key_vault_allowed_ip_cidrs = []

  tags = {
    project     = "azure-and-powershell-demo-lab"
    environment = "dev"
  }
}
