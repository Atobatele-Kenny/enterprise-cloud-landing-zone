terraform {
  required_version = ">= 1.6"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
provider "azurerm" {
  features {}
  subscription_id = var.admin_subscription_id
}
variable "admin_subscription_id" { type = string }
variable "parent_management_group_id" { type = string }
variable "prefix" { type = string }
variable "inventory_path" {
  type    = string
  default = "../examples/estate.json"
}
locals {
  subscriptions = jsondecode(file("${path.root}/${var.inventory_path}")).subscriptions
}
variable "network_group_object_id" { type = string }
variable "allowed_locations" {
  type    = list(string)
  default = ["uksouth", "ukwest"]
}
variable "location_effect" {
  type    = string
  default = "Audit"
  validation {
    condition     = contains(["Audit", "Deny", "Disabled"], var.location_effect)
    error_message = "Choose Audit, Deny or Disabled."
  }
}
resource "azurerm_management_group" "enterprise" {
  name                       = "${var.prefix}-enterprise"
  parent_management_group_id = var.parent_management_group_id
}
resource "azurerm_management_group" "branch" {
  for_each                   = toset(["platform", "landing-zones"])
  name                       = "${var.prefix}-${each.key}"
  parent_management_group_id = azurerm_management_group.enterprise.id
}
resource "azurerm_management_group" "leaf" {
  for_each                   = { connectivity = "platform", management = "platform", corp = "landing-zones", online = "landing-zones" }
  name                       = "${var.prefix}-${each.key}"
  parent_management_group_id = azurerm_management_group.branch[each.value].id
}
resource "azurerm_management_group_subscription_association" "estate" {
  for_each            = local.subscriptions
  management_group_id = azurerm_management_group.leaf[each.key].id
  subscription_id     = "/subscriptions/${each.value}"
}
resource "azurerm_policy_definition" "locations" {
  name                = "${var.prefix}-resource-locations"
  policy_type         = "Custom"
  mode                = "Indexed"
  display_name        = "Approved regional resource locations"
  management_group_id = azurerm_management_group.enterprise.id
  policy_rule = jsonencode({
    if = { allOf = [
      { field = "location", notIn = "[parameters('locations')]" },
      { field = "location", notEquals = "global" }
    ] }
    then = { effect = "[parameters('effect')]" }
  })
  parameters = jsonencode({
    locations = { type = "Array" }
    effect    = { type = "String", allowedValues = ["Audit", "Deny", "Disabled"] }
  })
}
resource "azurerm_management_group_policy_assignment" "locations" {
  name                 = "approved-locations"
  management_group_id  = azurerm_management_group.enterprise.id
  policy_definition_id = azurerm_policy_definition.locations.id
  parameters = jsonencode({
    locations = { value = var.allowed_locations }
    effect    = { value = var.location_effect }
  })
}
resource "azurerm_role_assignment" "network" {
  scope                = "/subscriptions/${local.subscriptions.connectivity}"
  role_definition_name = "Network Contributor"
  principal_id         = var.network_group_object_id
}
