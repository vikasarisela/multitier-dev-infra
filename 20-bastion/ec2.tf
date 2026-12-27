resource "aws_instance" "terraform" {
  ami           = local.ami_id

  instance_type = var.instance_type
  subnet_id =  local.public_subnet_id
  vpc_security_group_ids = [local.bastion_sg_id]

  user_data = file("bastion.sh")
  tags = {
    Name = "bastion"
    terraform = true
  }
}



