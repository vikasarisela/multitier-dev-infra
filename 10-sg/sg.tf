

module "sg" {
  count = length(var.sg_names)
  source = "git::https://github.com/vikasarisela/sg-module-terraform.git?ref=main"
  project = var.project
  environment = var.environment
  sg_name = var.sg_names[count.index]
  vpc_id = local.vpc_id
}


# when count is used the return will list for example 4 we have send the list of four will be recieved 