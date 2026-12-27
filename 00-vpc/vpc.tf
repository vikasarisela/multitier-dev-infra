module "roboshop_vpc" {
  source = "git::https://github.com/vikasarisela/vpc-module-terraform.git?ref=main"
  cidr_block = "10.0.0.0/16"
  project = var.project
  environment = var.environment

}

