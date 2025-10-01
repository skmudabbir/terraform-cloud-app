
resource "azurerm_resource_group" "rg" {
  name     = "${var.project}-rg"
  location = var.location
}

resource "azurerm_virtual_network" "vnet" {
  name                = "${var.project}-vnet"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = [var.vnet_cidr]
}

resource "azurerm_subnet" "app" {
  name                 = "app-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_app]
}

resource "azurerm_subnet" "db" {
  name                 = "db-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_db]
  delegation {
    name = "fs"
    service_delegation { name = "Microsoft.DBforMySQL/flexibleServers", actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"] }
  }
}

resource "azurerm_mysql_flexible_server" "mysql" {
  name                = "${var.project}-mysql"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  administrator_login    = var.db_username
  administrator_password = var.db_password
  sku_name = "B_Standard_B1ms"
  version  = "8.0.21"
  delegated_subnet_id = azurerm_subnet.db.id
  high_availability { mode = "Disabled" }
}

resource "azurerm_mysql_flexible_database" "db" {
  name                = var.db_name
  resource_group_name = azurerm_resource_group.rg.name
  server_name         = azurerm_mysql_flexible_server.mysql.name
  charset             = "utf8"
  collation           = "utf8_general_ci"
}

resource "azurerm_container_registry" "acr" {
  name                = "${var.project}acr123"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"
  admin_enabled       = true
}

output "acr_login_server" { value = azurerm_container_registry.acr.login_server }
output "mysql_fqdn"       { value = azurerm_mysql_flexible_server.mysql.fqdn }
