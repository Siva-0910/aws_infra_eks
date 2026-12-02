variable "project" {
  default = "roboshop"
}
variable "environment" {
  default = "dev"
}
variable "sg_description" {
  default = "to_allowall_traffic"
}
variable "mongodb_vpn_ports" {
  default = [22, 27017]
}