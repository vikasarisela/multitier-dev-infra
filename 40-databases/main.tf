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
    private_key = "DevOps321"   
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
      "sudo /opt/roboshop/ansible/bootstrap.sh 'mongodb'"
     ]
  }

}
  




