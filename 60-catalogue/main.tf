resource "aws_instance" "catalogue" {
  ami        = local.ami_id
  instance_type = var.instance_type
  subnet_id =  local.backend_subnet_id
  vpc_security_group_ids = [local.catalogue_sg_id]
  tags = merge(local.common_tags, {
    Name = "${local.common_name_suffix}-catagloue"
  })
}

resource "terraform_data" "catalogue" {
  triggers_replace = [
    aws_instance.catalogue.id
  ]

  connection {
    type        = "ssh"
    user        = "ec2-user"                        
    password = "DevOps321"   
    host        = aws_instance.catalogue.private_ip      
  }
  
   # 2. Copy the local file to the server
  provisioner "file" {
    source      = "${path.module}/catalogue.sh"          # Path on your laptop / CI machine
    destination = "/tmp/catalogue.sh"     # Path on the remote EC2 server
  }

  provisioner "remote-exec" {
    inline = [ 
      "sudo mkdir -p /opt/roboshop/ansible",
      "sudo mv /tmp/catalogue.sh /opt/roboshop/ansible/catalogue.sh",
      "sudo chmod +x /opt/roboshop/ansible/catalogue.sh",
      "sudo /opt/roboshop/ansible/catalogue.sh 'catalogue' 'env'"
     ]
  }

}
#=========================

resource "aws_ec2_instance_state" "catalogue_state" {
  instance_id = aws_instance.catalogue.id
  state       = "stopped"
  depends_on = [terraform_data.catalogue]
}

# 3. Take the AMI snapshot once stopped
resource "aws_ami_from_instance" "catalogue" {
  name          = "${local.common_name_suffix}-catalogue-ami"
  source_instance_id = aws_instance.catagloue.id

  # Ensures the instance is completely stopped before snapshotting
  depends_on = [aws_ec2_instance_state.catalogue_state]

  tags = merge (
        local.common_tags,
        {
            Name = "${local.common_name_suffix}-catalogue-ami" # roboshop-dev-mongodb
        }
  )
}

# ========================================



resource "aws_lb_target_group" "catalogue" {
  
	#It is just a virtual list of IP addresses/instance IDs that the ALB forwards traffic to.

  name     = "${local.common_name_suffix}-catalogue"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = local.vpc_id
  deregistration_delay = 60 # waiting period before deleting the instance

  health_check {
    healthy_threshold = 2
    interval = 10
    matcher = "200-299"
    path = "/health"
    port = 8080
    protocol = "HTTP" 
    timeout = 2
    unhealthy_threshold = 2
  }
}

 resource "aws_launch_template" "catalogue" {
  name = "${local.common_name_suffix}-catalogue"
  image_id = aws_ami_from_instance.catalogue.id

  instance_initiated_shutdown_behavior = "terminate"
  #only handles clean OS shutdowns (someone or a script runs shutdown inside Linux).
  instance_type = "t3.micro"

  vpc_security_group_ids = [local.catalogue_sg_id]


  # when we run terraform apply again, a new version will be created with new AMI ID
  update_default_version = true

  # tags attached to the instance
  tag_specifications {
    resource_type = "instance"

    tags = merge(
      local.common_tags,
      {
        Name = "${local.common_name_suffix}-catalogue"
      }
    )
  }

  # tags attached to the volume created by instance
  tag_specifications {
    resource_type = "volume"

    tags = merge(
      local.common_tags,
      {
        Name = "${local.common_name_suffix}-catalogue"
      }
    )
  }

  # tags attached to the launch template
  tags = merge(
      local.common_tags,
      {
        Name = "${local.common_name_suffix}-catalogue"
      }
  )

}


resource "aws_autoscaling_group" "catalogue" {
  #1 ASG resource, and that single ASG manages EC2 instances in both us-east-1a and us-east-1b simultaneously
  name                      = "${local.common_name_suffix}-catalogue"
  max_size                  = 10
  min_size                  = 1
  health_check_grace_period = 100
  health_check_type         = "ELB"
  desired_capacity          = 1 
  force_delete              = false
  launch_template {
    id      = aws_launch_template.catalogue.id
    version = aws_launch_template.catalogue.latest_version
  }
  vpc_zone_identifier       = local.backend_subnet_ids
  target_group_arns = [aws_lb_target_group.catalogue.arn]

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50 # atleast 50% of the instances should be up and running
    }
    triggers = ["launch_template"]
  }
  
  dynamic "tag" {  # we will get the iterator with name as tag
    for_each = merge(
      local.common_tags,
      {
        Name = "${local.common_name_suffix}-catalogue"
      }
    )
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  timeouts {
    delete = "15m"
  }

}

resource "aws_autoscaling_policy" "catalogue" {
  autoscaling_group_name = aws_autoscaling_group.catalogue.name
  name                   = "${local.common_name_suffix}-catalogue"
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 75.0
  }
}

resource "aws_lb_listener_rule" "catalogue" {
  listener_arn = local.backend_alb_listener_arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.catalogue.arn
  }

  condition {
    host_header {
      values = ["catalogue.backend-alb-${var.environment}.${var.domain_name}"]
    }
  }
}