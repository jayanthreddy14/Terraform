resource "aws_security_group" "ec2" {

  name_prefix = "${var.project_name}-ec2-"

  description = "Private EC2 security group"

  vpc_id = var.vpc_id

  tags = {
    Name = "${var.project_name}-ec2-sg"
  }
}