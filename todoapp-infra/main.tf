module "resource_group" {
  source              = "../module/azurerm_resource_group"
  resource_group_name = "rg-loadbalancer"
  location_name       = "centralindia"
}

module "vnet" {
  source             = "../module/azurerm_vnet"
  vnet_name          = "vnet-loadbalancer"
  location_name      = "centralindia"
  rg_name            = "rg-loadbalancer"
  vnet_address_space = ["10.0.0.0/16"]
  depends_on         = [module.resource_group]
}
module "subnet" {
  source                  = "../module/azurerm_subnet"
  subnet_name             = "subnet-loadbalancer"
  rg_name                 = "rg-loadbalancer"
  vnet_name               = "vnet-loadbalancer"
  subnet_address_prefixes = ["10.0.1.0/24"]
  depends_on              = [module.vnet]
}

module "vm-king" {
  source          = "../module/azurerm_virtual_machine"
  vm_name         = "vm-king"
  location_name   = "centralindia"
  rg_name         = "rg-loadbalancer"
  vm_size         = "Standard_B1s"
  admin_username  = "rajnish"
  admin_password  = "Rajnish@1988"
  image_publisher = "Canonical"
  image_offer     = "UbuntuServer"
  image_sku       = "18.04-LTS"
  nic_name        = "nic-king-vm"
  vnet_name       = "vnet-loadbalancer"
  subnet_name     = "subnet-loadbalancer"
  depends_on      = [module.vnet, module.subnet]
}
module "vm-queen" {
  source          = "../module/azurerm_virtual_machine"
  vm_name         = "vm-queen"
  location_name   = "centralindia"
  rg_name         = "rg-loadbalancer"
  vm_size         = "Standard_B1s"
  admin_username  = "rajnish"
  admin_password  = "Rajnish@1988"
  image_publisher = "Canonical"
  image_offer     = "UbuntuServer"
  image_sku       = "18.04-LTS"
  nic_name        = "nic-queen-vm"
  vnet_name       = "vnet-loadbalancer"
  subnet_name     = "subnet-loadbalancer"
  depends_on      = [module.vnet, module.subnet]
}

module "pip_lb" {
  source            = "../module/azurerm_public_ip"
  pip_name          = "lb-pip"
  location_name     = "centralindia"
  rg_name           = "rg-loadbalancer"
  allocation_method = "Static"
  depends_on        = [module.resource_group]
}

module "loadbalancer" {
  source     = "../module/azurerm_Loadbalancer"
  depends_on = [module.pip_lb]
}

module "king2lb" {
  source                = "../module/azurerm_nic_backend_address_pool_association"
  nic_name              = "nic-king-vm"
  resource_group_name   = "rg-loadbalancer"
  lb_name               = "TestLoadBalancer"
  bap_name              = "BackEndAddressPool"
  ip_configuration_name = "internal"
  depends_on            = [module.vm-king, module.loadbalancer]
}

module "queen2lb" {
  source                = "../module/azurerm_nic_backend_address_pool_association"
  nic_name              = "nic-queen-vm"
  resource_group_name   = "rg-loadbalancer"
  lb_name               = "TestLoadBalancer"
  bap_name              = "BackEndAddressPool"
  ip_configuration_name = "internal"
  depends_on            = [module.vm-queen, module.loadbalancer]

}
module "nsg" {
  source    = "../module/azurerm_nsg"
  subnet_id = module.subnet.subnet_id
  depends_on = [module.subnet]
}
module "bastion" {
  source     = "../module/azurerm_bastion"

}