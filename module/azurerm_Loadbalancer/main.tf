data "azurerm_public_ip" "pip" {
  name                = "lb-pip"
  resource_group_name = "rg-loadbalancer"
}


resource "azurerm_lb" "loadbalancer" {
  name                = "TestLoadBalancer"
  location            = "centralindia"
  resource_group_name = "rg-loadbalancer"

  frontend_ip_configuration {
    name                 = "PublicIPAddress"
    public_ip_address_id = data.azurerm_public_ip.pip.id
  }
}

resource "azurerm_lb_backend_address_pool" "pool" {
  loadbalancer_id = azurerm_lb.loadbalancer.id
  name            = "BackEndAddressPool"
}

resource "azurerm_lb_probe" "healthprobe" {
  loadbalancer_id = azurerm_lb.loadbalancer.id
  name            = "ssh-running-probe"
  port            = 22
}

resource "azurerm_lb_rule" "lbrule" {
  loadbalancer_id                = azurerm_lb.loadbalancer.id
  name                           = "LBRule"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "PublicIPAddress"
  backend_address_pool_ids         = [azurerm_lb_backend_address_pool.pool.id]
  probe_id                       = azurerm_lb_probe.healthprobe.id
}