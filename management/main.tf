terraform {
  required_version = ">= 1.6"
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
variable "management_subscription_id" { type = string }
variable "monitored_subscription_ids" { type = set(string) }
variable "location" {
  type = string
  default = "uksouth"
}
provider "azurerm" {
  features {}
  subscription_id = var.management_subscription_id
}
resource "azurerm_resource_group" "management" {
  name = "rg-platform-management"
  location = var.location
}
resource "azurerm_log_analytics_workspace" "central" {
  name = "law-platform-reference"
  resource_group_name = azurerm_resource_group.management.name
  location = var.location
  sku = "PerGB2018"
  retention_in_days = 90
}
resource "azurerm_monitor_diagnostic_setting" "activity" {
  for_each = var.monitored_subscription_ids
  name = "central-activity"
  target_resource_id = "/subscriptions/${each.value}"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.central.id
  enabled_log { category = "Administrative" }
  enabled_log { category = "Security" }
  enabled_log { category = "Policy" }
}
