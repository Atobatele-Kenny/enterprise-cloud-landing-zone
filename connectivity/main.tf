terraform {
  required_version = ">= 1.6"
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
variable "connectivity_subscription_id" { type = string }
variable "corp_subscription_id" { type = string }
variable "online_subscription_id" { type = string }
variable "location" {
  type = string
  default = "uksouth"
}
provider "azurerm" {
  features {}
  subscription_id = var.connectivity_subscription_id
}
provider "azurerm" {
  alias = "corp"
  features {}
  subscription_id = var.corp_subscription_id
}
provider "azurerm" {
  alias = "online"
  features {}
  subscription_id = var.online_subscription_id
}
resource "azurerm_resource_group" "hub" {
  name = "rg-platform-connectivity"
  location = var.location
}
resource "azurerm_virtual_network" "hub" {
  name = "vnet-platform-hub"
  resource_group_name = azurerm_resource_group.hub.name
  location = var.location
  address_space = ["10.0.0.0/16"]
}
module "corp" {
  source = "./modules/spoke"
  providers = { azurerm = azurerm.corp }
  name = "corp"
  location = var.location
  cidr = "10.10.0.0/16"
  subnet = "10.10.1.0/24"
  hub_id = azurerm_virtual_network.hub.id
}
module "online" {
  source = "./modules/spoke"
  providers = { azurerm = azurerm.online }
  name = "online"
  location = var.location
  cidr = "10.20.0.0/16"
  subnet = "10.20.1.0/24"
  hub_id = azurerm_virtual_network.hub.id
}
resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  for_each = { corp = module.corp.vnet_id, online = module.online.vnet_id }
  name = "hub-to-${each.key}"
  resource_group_name = azurerm_resource_group.hub.name
  virtual_network_name = azurerm_virtual_network.hub.name
  remote_virtual_network_id = each.value
  allow_forwarded_traffic = false
  allow_gateway_transit = false
}
resource "azurerm_private_dns_zone" "blob" {
  name = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.hub.name
}
resource "azurerm_private_dns_zone_virtual_network_link" "estate" {
  for_each = { hub = azurerm_virtual_network.hub.id, corp = module.corp.vnet_id, online = module.online.vnet_id }
  name = "link-${each.key}"
  resource_group_name = azurerm_resource_group.hub.name
  private_dns_zone_name = azurerm_private_dns_zone.blob.name
  virtual_network_id = each.value
  registration_enabled = false
}
