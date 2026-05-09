## This block of code is specifying which terraform provider I am using
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.71.0"
    }
  }
}

## This block of code is used for configuring the provider with necessary features and options
provider "azurerm"{
    # resource_provider_registration = "none"
    features {}
}

## This block of code is used for creating a resource group in azure under Central India location
resource "azurerm_resource_group" "rg" {
    name = "sathvik-rg-1"
    location = "Central India"   
}
## Here rg refers to the reference name of the resource group being created, it can be anything but should be unique within the same resource type

## This block of code is used for creating a virtual network
resource "azurerm_virtual_network" "vnet" {
    name = "sathvik-vnet-1"
    resource_group_name = azurerm_resource_group.rg.name
    location = azurerm_resource_group.rg.location
    address_space = ["10.0.0.0/16"]
}

## This block of code will be used for creating a subnet within the virtual network
resource "azurerm_subnet" "subnet" {
    name = "sathvik-subnet-1"
    resource_group_name = azurerm_resource_group.rg.name
    virtual_network_name = azurerm_virtual_network.vnet.name
    address_prefixes = ["10.0.0.0/24"]
}

## This block of code is used for creating a NIC along with IP configuration
resource "azurerm_network_interface" "nic" {
    name = "sathvik-nic"
    resource_group_name = azurerm_resource_group.rg.name
    location = azurerm_resource_group.rg.location
    ip_configuration {
        name = "sathvik-test-ipconfig"
        subnet_id = azurerm_subnet.subnet.id
        private_ip_address_allocation = "Dynamic"
        public_ip_address_id = azurerm_public_ip.public_ip.id
    }
}

## This block of code is used for creating a VM
resource "azurerm_linux_virtual_machine" "vm" {
    name = "sathvik-vm-1"
    resource_group_name = azurerm_resource_group.rg.name
    location = azurerm_resource_group.rg.location
    network_interface_ids = [azurerm_network_interface.nic.id]
    size = "Standard_B2ats_v2"

    ## Credentials for logging into the VM
    admin_username = "sathvik"
    admin_password = "Sathvik_azure@2026."
    disable_password_authentication = false

    ## The ubuntu version and image that our VM should be based on
    source_image_reference {
        publisher = "Canonical"
        offer = "0001-com-ubuntu-server-jammy"
        sku = "22_04-lts-gen2"
        version = "latest"
    }

    ## Storage type that we are using for our VM
    os_disk {
        name = "sathvik-disk"
        caching = "ReadWrite"
        storage_account_type = "Premium_LRS"
    }
}

resource "azurerm_network_security_group" "nsg" {
    name = "sathvik-nsg"
    resource_group_name = azurerm_resource_group.rg.name
    location = azurerm_resource_group.rg.location


    security_rule {
        name = "SSH"
        priority = 100
        direction = "Inbound"
        access = "Allow"
        protocol = "Tcp"
        source_port_range = "*"
        destination_port_range = "22"
        source_address_prefix = "*"
        destination_address_prefix = "*"
    }
}

resource "azurerm_subnet_network_security_group_association" "subnet_nsg_association" {
    subnet_id = azurerm_subnet.subnet.id
    network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_public_ip" "public_ip" {
    name = "sathvik-public-ip"
    resource_group_name = azurerm_resource_group.rg.name
    location = azurerm_resource_group.rg.location
    allocation_method = "Static"
    sku = "Standard"
}