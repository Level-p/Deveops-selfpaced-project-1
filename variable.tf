# vpc cidr block
variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

# media bucket name
variable "media-bucket-name" {
  default = "media-bucket-eu2"
}

# public subnet-1 cidr block
variable "public_subnet1_cidr" {
  default = "10.0.1.0/24"
}

# availability zone public subnet 1
variable "az1" {
  default = "eu-west-3a"
}

# public subnet-2 cidr block
variable "public_subnet2_cidr" {
  default = "10.0.2.0/24"
}

# availability zone public subnet 2
variable "az2" {
  default = "eu-west-3b"
}

# private subnet-1 cidr block
variable "private_subnet1_cidr" {
  default = "10.0.3.0/24"
}

# private subnet-2 cidr block
variable "private_subnet2_cidr" {
  default = "10.0.4.0/24"
}

# webserver ami
variable "ami_webserver_redhart" {
  default = "ami-0574a94188d1b84a1"
}

# webserver instance type
variable "instance_type" {
  default = "t2.micro"
}

# database name
variable "db_name" {
  default = "wordpress_db"
}

# database username
variable "db_username" {
  default = "admin"
}

# database password
variable "db_password" {
  default = "admin123"
}