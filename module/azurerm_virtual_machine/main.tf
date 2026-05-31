resource "azurerm_network_interface" "nic" {
    name                = var.nic_name
    location            = var.location_name
    resource_group_name = var.rg_name

    ip_configuration {
        name                          = "internal"
        subnet_id                     = data.azurerm_subnet.frontend.id
        private_ip_address_allocation = "Dynamic"
    }
}

resource "azurerm_linux_virtual_machine" "vm"{
    name                = var.vm_name
    resource_group_name = var.rg_name
    location            = var.location_name
    size                = var.vm_size
    admin_username      = var.admin_username
    admin_password      = var.admin_password
    disable_password_authentication = false
    network_interface_ids = [azurerm_network_interface.nic.id]
    
    os_disk {
        caching              = "ReadWrite"
        storage_account_type = "Standard_LRS"
    }
    source_image_reference {
        publisher = var.image_publisher
        offer     = var.image_offer
        sku       = var.image_sku
        version   = "latest"
    }

    custom_data = base64encode(<<EOF
#!/bin/bash
apt-get update -y
apt-get install -y nginx
systemctl enable nginx
systemctl start nginx
echo "<h1>Welcome to the Devops Insider Team ! Nginx installed via Custom Data Script</h1>" > /var/www/html/index.html
EOF
  )

}