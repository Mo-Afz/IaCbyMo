resource "azurerm_policy_definition" "deny_public_ip" {
  name         = "deny-public-ip"
  policy_type  = "Custom"
  mode         = "All"
  display_name = "Deny Public IP Allocation"
  description  = "Prevents the creation of public IP addresses within the assigned scope."

  policy_rule = jsonencode({
    if = {
      field  = "type"
      equals = "Microsoft.Network/publicIPAddresses"
    }
    then = {
      effect = "deny"
    }
  })
}

resource "azurerm_policy_definition" "require_tags" {
  name         = "require-tags"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Require Resource Tags"
  description  = "Denies resources that are created without any tags."

  policy_rule = jsonencode({
    if = {
      field  = "tags"
      exists = false
    }
    then = {
      effect = "deny"
    }
  })
}

resource "azurerm_policy_definition" "allowed_locations" {
  name         = "allowed-locations"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Restrict Locations to USA Regions"
  description  = "Allows resources to be created only in the configured list of Azure regions."

  policy_rule = jsonencode({
    if = {
      not = {
        field = "location"
        in    = var.allowed_locations
      }
    }
    then = {
      effect = "deny"
    }
  })
}

resource "azurerm_resource_group_policy_assignment" "assign_public_ip" {
  name                 = "deny-public-ip-assignment"
  policy_definition_id = azurerm_policy_definition.deny_public_ip.id
  resource_group_id    = var.resource_group_id
}

resource "azurerm_resource_group_policy_assignment" "assign_tags" {
  name                 = "require-tags-assignment"
  policy_definition_id = azurerm_policy_definition.require_tags.id
  resource_group_id    = var.resource_group_id
}

resource "azurerm_resource_group_policy_assignment" "assign_locations" {
  name                 = "allowed-locations-assignment"
  policy_definition_id = azurerm_policy_definition.allowed_locations.id
  resource_group_id    = var.resource_group_id
}
