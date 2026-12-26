resource "aws_ssm_parameter" "vpc_id" {
  name = "/${var.project}/${var.environment}/vpc_id"
  type = "String"
  value = module.roboshop_vpc.vpc_id
}

resource "aws_ssm_parameter" "public_subnet_ids" {
  name  = "/${var.project}/${var.environment}/public_subnet_ids"
  type  = "StringList"
  value = join("," , module.roboshop_vpc.frontend_subnet_ids)
}

resource "aws_ssm_parameter" "backend_subnet_ids" {
  name  = "/${var.project}/${var.environment}/backend_subnet_ids"
  type  = "StringList"
  value = join("," , module.roboshop_vpc.backend_subnet_ids)
}

resource "aws_ssm_parameter" "database_subnet_ids" {
  name  = "/${var.project}/${var.environment}/database_subnet_ids"
  type  = "StringList"
  value = join("," , module.roboshop_vpc.database_subnet_ids)
}