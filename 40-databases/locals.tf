locals {
        common_name_suffix = "${var.project}-${var.environment}"

     # ami_id = data.aws_ami.joindevops.id
      database_subnet_id = split("," , data.aws_ssm_parameter.database_subnet_ids.value)[0]
      mongodb_sg_id = data.aws_ssm_parameter.mongodb_sg_id.value
      redis_sg_id = data.aws_ssm_parameter.redis_sg_id.value
      rabbimq_sg_id = data.aws_ssm_parameter.rabbitmq_sg_id.value
      mysql_sg_id = data.aws_ssm_parameter.mysql_sg_id.value
      ami_id = data.aws_ami.joindevops.id
      common_tags = {
          Project     = "3-tier-web-app"
          Environment = "dev"
          ManagedBy   = "Terraform"
          Owner       = "platform-team"
     }
}

