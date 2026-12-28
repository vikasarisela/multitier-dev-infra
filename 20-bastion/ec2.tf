resource "aws_instance" "bastion" {
  ami           = local.ami_id

  instance_type = var.instance_type
  subnet_id =  local.public_subnet_id
  vpc_security_group_ids = [local.bastion_sg_id]
    iam_instance_profile = aws_iam_instance_profile.bastion.name
      user_data = file("bastion.sh")

  
  tags = {
    Name = "bastion"
    terraform = true
  }
}

resource "aws_iam_instance_profile" "bastion" {
  name = "bastion"
  role = "bastion-admin-role"
}



