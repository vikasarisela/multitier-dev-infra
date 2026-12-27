variable "ami_id" {
    type = string
  default = "ami-0055977a6e828a4f4"
}

variable "instance_type" {
    type = string
  default = "t3.micro"
}

variable "project" {
  type = string
  default = "roboshop"
}

variable "environment" {
  type = string
  default = "dev"
}