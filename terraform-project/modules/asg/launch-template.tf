# Get Amazon Linux 2023 AMI

data "aws_ssm_parameter" "amazon_linux" {

  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}


# Create Launch Template

resource "aws_launch_template" "app" {

  name_prefix = "${var.project_name}-${var.environment}-app-"

  image_id = data.aws_ssm_parameter.amazon_linux.value

  instance_type = var.instance_type

  vpc_security_group_ids = [
    aws_security_group.app.id
  ]

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  block_device_mappings {

    device_name = "/dev/xvda"

    ebs {
      volume_size = 30
      volume_type = "gp3"
      encrypted   = true
      delete_on_termination = true
    }
  }

  tag_specifications {

    resource_type = "instance"

    tags = {
      Name        = "${var.project_name}-${var.environment}-app"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }

  update_default_version = true
}