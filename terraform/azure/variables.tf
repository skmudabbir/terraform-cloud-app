
variable "project" { type = string  default = "bookapp" }
variable "location" { type = string default = "eastus" }
variable "vnet_cidr" { type = string default = "10.20.0.0/16" }
variable "subnet_app" { type = string default = "10.20.1.0/24" }
variable "subnet_db"  { type = string default = "10.20.2.0/24" }

variable "db_username" { type = string default = "bookuser" }
variable "db_password" { type = string default = "bookpass" }
variable "db_name"     { type = string default = "bookdb" }
