
variable "project" { type = string  default = "bookapp" }
variable "region"  { type = string  default = "us-east-1" }
variable "vpc_cidr" { type = string default = "10.10.0.0/16" }
variable "public_subnets"  { type = list(string) default = ["10.10.1.0/24","10.10.2.0/24"] }
variable "private_subnets" { type = list(string) default = ["10.10.11.0/24","10.10.12.0/24"] }

variable "db_username" { type = string default = "bookuser" }
variable "db_password" { type = string default = "bookpass" }
variable "db_name"     { type = string default = "bookdb" }
