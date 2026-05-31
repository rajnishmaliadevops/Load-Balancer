resource "azurerm_subnet" "bastionsubnet" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = "rg-loadbalancer"
  virtual_network_name = "vnet-loadbalancer"
  address_prefixes     = ["10.0.3.0/25"]
}

resource "azurerm_public_ip" "pip" {
  name                = "bastion-pip"
  location            = "centralindia"
  resource_group_name = "rg-loadbalancer"
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_bastion_host" "bastion" {
  name                = "bastion-vm"
  location            = "centralindia"
  resource_group_name = "rg-loadbalancer"
  

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.bastionsubnet.id
    public_ip_address_id = azurerm_public_ip.pip.id
  }
}


