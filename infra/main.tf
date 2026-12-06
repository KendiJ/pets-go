
resource "azurerm_resource_group" "pethub" {
  name     = "${var.project_name}-rg"
  location = var.location
}

resource "azurerm_virtual_network" "pethub" {
  name                = "${var.project_name}-vnet"
  location            = var.location
  resource_group_name = azurerm_resource_group.pethub.name
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "pethub" {
  name                 = "${var.project_name}-subnet"
  resource_group_name  = azurerm_resource_group.pethub.name
  virtual_network_name = azurerm_virtual_network.pethub.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "pethub" {
  name                = "${var.project_name}-ip"
  resource_group_name = azurerm_resource_group.pethub.name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_security_group" "pethub" {
  name                = "${var.project_name}-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.pethub.name

  security_rule {
    name                       = "AllowHTTP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface" "pethub" {
  name                = "${var.project_name}-nic"
  location            = var.location
  resource_group_name = azurerm_resource_group.pethub.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.pethub.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pethub.id
  }
}

resource "azurerm_network_interface_security_group_association" "pethub" {
  network_interface_id      = azurerm_network_interface.pethub.id
  network_security_group_id = azurerm_network_security_group.pethub.id
}

resource "azurerm_linux_virtual_machine" "pethub" {
  name                = "${var.project_name}-vm"
  resource_group_name = azurerm_resource_group.pethub.name
  location            = var.location
  size                = var.vm_size

  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.pethub.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  custom_data = base64encode(
    file("${path.module}/cloud-init.yaml")
  )

  depends_on = [
    azurerm_network_interface_security_group_association.pethub
  ]

  tags = {
    project     = "PetHub"
    environment = "production"
    managed_by  = "OpenTofu"
  }
}
