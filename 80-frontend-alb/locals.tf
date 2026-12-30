locals {
        common_name_suffix = "${var.project}-${var.environment}"

     # ami_id = data.aws_ami.joindevops.id
      frontend_subnet_id = split("," , data.aws_ssm_parameter.frontend_subnet_ids.value)[0]
      frontend_subnet_ids = split("," , data.aws_ssm_parameter.frontend_subnet_ids.value)
      catalogue_sg_id = data.aws_ssm_parameter.catalogue_sg_id.value
      vpc_id = data.aws_ssm_parameter.vpc_id.value
      frontend_alb_listener_arn = data.aws_ssm_parameter.frontend_alb_listener_arn.value
       frontend_alb_sg_id  = data.aws_ssm_parameter.frontend_alb_sg_id.value
       frontend_alb_certificate_arn = data.aws_ssm_parameter.frontend_alb_certificate_arn
         
      azs = data.aws_availability_zones.available.names[0]

      ami_id = data.aws_ami.joindevops.id
      common_tags = {
          Project     = "3-tier-web-app"
          Environment = "dev"
          ManagedBy   = "Terraform"
          Owner       = "platform-team"
     }
}

