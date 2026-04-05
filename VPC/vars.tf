variable "aws_region_primary" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "eu-central-1" 
}
variable "aws_region_secondary" {
  description = "The second AWS region to deploy resources in."
  type        = string
  default     = "eu-west-1" 
}
variable "primary_vpc_cidr" {
    type = string
    description = "The CIDR block for the primary VPC"
    default = "10.0.0.0/16"
  
}
variable "secondary_vpc_cidr" {
    type = string
    description = "The CIDR block for the secondary VPC"
    default = "10.1.0.0/16"
  
}
variable "instance_type" {
  type = string
  default = "t3.micro"
}
variable "primary_key_name" {
  type = string
  default = ""
}
variable "secondary_key_name" {
  type = string
  default = ""
}