module "roboshop_vpc" {
  source = "../../vpc-module -terraform"
  cidr_block = "10.0.0.0/16"
  project = var.project
  environment = var.environment

}

