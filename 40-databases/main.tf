resource "aws_instance" "mongodb" {
  ami        = local.ami_id

  instance_type = var.instance_type
  subnet_id =  local.database_subnet_id
  vpc_security_group_ids = [local.mongodb_sg_id]
  tags = merge(local.common_tags, {
    Name = "${local.common_name_suffix}-mongodb"
  })
}

resource "terraform_data" "mongodb" {
  triggers_replace = [
    aws_instance.mongodb.id
  ]

  connection {
    type        = "ssh"
    user        = "ec2-user"                        
    password = "DevOps321"   
    host        = aws_instance.mongodb.private_ip      
  }
  
   # 2. Copy the local file to the server
  provisioner "file" {
    source      = "${path.module}/bootstrap.sh"          # Path on your laptop / CI machine
    destination = "/tmp/bootstrap.sh"     # Path on the remote EC2 server
  }

  provisioner "remote-exec" {
    inline = [ 
      "sudo mkdir -p /opt/roboshop/ansible",
      "sudo mv /tmp/bootstrap.sh /opt/roboshop/ansible/bootstrap.sh",
      "sudo chmod +x /opt/roboshop/ansible/bootstrap.sh",
      "sudo /opt/roboshop/ansible/bootstrap.sh mongodb ${var.environment}"
     ]
  }

}

#===============================================================redis================
resource "aws_instance" "redis" {
  ami        = local.ami_id

  instance_type = var.instance_type
  subnet_id =  local.database_subnet_id
  vpc_security_group_ids = [local.redis_sg_id]
  tags = merge(local.common_tags, {
    Name = "${local.common_name_suffix}-redis"
  })
}


resource "terraform_data" "redis" {
  triggers_replace = [
    aws_instance.redis.id
  ]

  connection {
    type        = "ssh"
    user        = "ec2-user"                        
    password = "DevOps321"   
    host        = aws_instance.redis.private_ip      
  }
  
   # 2. Copy the local file to the server
  provisioner "file" {
    source      = "${path.module}/bootstrap.sh"          # Path on your laptop / CI machine
    destination = "/tmp/bootstrap.sh"     # Path on the remote EC2 server
  }

  provisioner "remote-exec" {
    inline = [ 
      "sudo mkdir -p /opt/roboshop/ansible",
      "sudo mv /tmp/bootstrap.sh /opt/roboshop/ansible/bootstrap.sh",
      "sudo chmod +x /opt/roboshop/ansible/bootstrap.sh",
      "sudo /opt/roboshop/ansible/bootstrap.sh redis ${var.environment}"
     ]
  }

}
  

#===========================================rabbitmq===========================
resource "aws_instance" "rabbitmq" {
  ami        = local.ami_id

  instance_type = var.instance_type
  subnet_id =  local.database_subnet_id
  vpc_security_group_ids = [local.rabbimq_sg_id]
  tags = merge(local.common_tags, {
    Name = "${local.common_name_suffix}-rabbitmq"
  })
}


resource "terraform_data" "rabbitmq" {
  triggers_replace = [
    aws_instance.rabbitmq.id
  ]

  connection {
    type        = "ssh"
    user        = "ec2-user"                        
    password = "DevOps321"   
    host        = aws_instance.rabbitmq.private_ip      
  }
  
   # 2. Copy the local file to the server
  provisioner "file" {
    source      = "${path.module}/bootstrap.sh"          # Path on your laptop / CI machine
    destination = "/tmp/bootstrap.sh"     # Path on the remote EC2 server
  }

  provisioner "remote-exec" {
    inline = [ 
      "sudo mkdir -p /opt/roboshop/ansible",
      "sudo mv /tmp/bootstrap.sh /opt/roboshop/ansible/bootstrap.sh",
      "sudo chmod +x /opt/roboshop/ansible/bootstrap.sh",
      "sudo /opt/roboshop/ansible/bootstrap.sh rabbitmq ${var.environment}"
     ]
  }

}


#==========================================mysql===============================

resource "aws_instance" "mysql" {
  ami        = local.ami_id

  instance_type = var.instance_type
  subnet_id =  local.database_subnet_id
  vpc_security_group_ids = [local.mysql_sg_id]
  iam_instance_profile = aws_iam_instance_profile.mysql.name
  
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "optional"
  }
  tags = merge(local.common_tags, {
    Name = "${local.common_name_suffix}-mysql"
  })
}

resource "aws_iam_instance_profile" "mysql" {
  name = "mysql"
  role = "EC2SSMParameterStore"
}

resource "terraform_data" "mysql" {
  triggers_replace = [
    aws_instance.mysql.id
  ]

  connection {
    type        = "ssh"
    user        = "ec2-user"                        
    password = "DevOps321"   
    host        = aws_instance.mysql.private_ip      
  }
  
   # 2. Copy the local file to the server
  provisioner "file" {
    source      = "${path.module}/bootstrap.sh"          # Path on your laptop / CI machine
    destination = "/tmp/bootstrap.sh"     # Path on the remote EC2 server
  }

  provisioner "remote-exec" {
    inline = [ 
      "sudo mkdir -p /opt/roboshop/ansible",
      "sudo mv /tmp/bootstrap.sh /opt/roboshop/ansible/bootstrap.sh",
      "sudo chmod +x /opt/roboshop/ansible/bootstrap.sh",
      "sudo /opt/roboshop/ansible/bootstrap.sh mysql dev"
     ]
  }

}

#==============================================================route53

resource "aws_route53_record" "mongodb" {
  zone_id = var.zone_id
  name    = "mongodb-${var.environment}.${var.domain_name}" 
  type    = "A"
  ttl     = 1
  records = [aws_instance.mongodb.private_ip]
  allow_overwrite = true
}

resource "aws_route53_record" "redis" {
  zone_id = var.zone_id
  name    = "redis-${var.environment}.${var.domain_name}" 
  type    = "A"
  ttl     = 1
  records = [aws_instance.redis.private_ip]
  allow_overwrite = true
}

resource "aws_route53_record" "mysql" {
  zone_id = var.zone_id
  name    = "mysql-${var.environment}.${var.domain_name}" 
  type    = "A"
  ttl     = 1
  records = [aws_instance.mysql.private_ip]
  allow_overwrite = true
}

resource "aws_route53_record" "rabbitmq" {
  zone_id = var.zone_id
  name    = "rabbitmq-${var.environment}.${var.domain_name}"
  type    = "A"
  ttl     = 1
  records = [aws_instance.rabbitmq.private_ip]
  allow_overwrite = true
}