
output "resource_group_name" {
  value = azurerm_resource_group.pethub.name
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.pethub.name
}

output "public_ip" {
  value = azurerm_public_ip.pethub.ip_address
}

output "api_url" {
  value = "http://${azurerm_public_ip.pethub.ip_address}"
}
