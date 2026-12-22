terraform {
  required_providers {
    azurerm = { source = "hashicorp/azurerm" }
  }
}
variable "name" { type = string }
variable "location" { type = string }
variable "cidr" { type = string }
variable "subnet" { type = string }
variable "hub_id" { type = string }
resource "azurerm_resource_group" "spoke" {
  name     = "rg-${var.name}-network"
  location = var.location
}
resource "azurerm_virtual_network" "spoke" {
  name                = "vnet-${var.name}"
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  address_space       = [var.cidr]
}
resource "azurerm_subnet" "workload" {
  name                            = "workload"
  resource_group_name             = azurerm_resource_group.spoke.name
  virtual_network_name            = azurerm_virtual_network.spoke.name
  address_prefixes                = [var.subnet]
  default_outbound_access_enabled = false
}
resource "azurerm_network_security_group" "workload" {
  name                = "nsg-${var.name}-workload"
  location            = var.location
  resource_group_name = azurerm_resource_group.spoke.name
  security_rule {
    name                       = "deny-unsolicited-inbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}
resource "azurerm_subnet_network_security_group_association" "workload" {
  subnet_id                 = azurerm_subnet.workload.id
  network_security_group_id = azurerm_network_security_group.workload.id
}
resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  name                      = "spoke-to-hub"
  resource_group_name       = azurerm_resource_group.spoke.name
  virtual_network_name      = azurerm_virtual_network.spoke.name
  remote_virtual_network_id = var.hub_id
  allow_forwarded_traffic   = false
  use_remote_gateways       = false
}
output "vnet_id" { value = azurerm_virtual_network.spoke.id }
