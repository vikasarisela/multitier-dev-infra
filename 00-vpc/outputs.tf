output "vpc_id" {
  value = module.roboshop_vpc.vpc_id
}

output "frontend_subnet_ids" {
  value = module.roboshop_vpc.frontend_subnet_ids
}

output "backend_subnet_ids" {
  value = module.roboshop_vpc.backend_subnet_ids
}

output "database_subnet_ids" {
  value = module.roboshop_vpc.database_subnet_ids
}
