resource "aws_instance" "terraform" {
  ami           = "ami-0055977a6e828a4f4"

  instance_type = var.instance_type
  subnet_id =  local.public_subnet_id
  vpc_security_group_ids = [local.bastion_sg_id]
  tags = {
    Name = "example_ec2"
    terraform = true
  }
}



