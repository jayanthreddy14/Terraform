resource "aws_autoscaling_group" "app" {

  name = "${var.project_name}-${var.environment}-app-asg"

  min_size = var.min_size

  max_size = var.max_size

  desired_capacity = var.desired_capacity

  # Deploy across private subnets

  vpc_zone_identifier = var.subnet_ids

  # Launch EC2 instances using template

  launch_template {

    id = aws_launch_template.app.id

    version = aws_launch_template.app.latest_version
  }

  # Basic EC2 health checks

  health_check_type = "EC2"

  health_check_grace_period = 300

  # Wait for IAM permissions to be attached

  depends_on = [
    aws_iam_role_policy_attachment.ssm
  ]

  tag {
    key                 = "Name"
    value               = "${var.project_name}-${var.environment}-app"
    propagate_at_launch = true
  }

  tag {
    key                 = "Environment"
    value               = var.environment
    propagate_at_launch = true
  }
}


resource "aws_autoscaling_policy" "cpu_target" {

  name = "${var.project_name}-${var.environment}-cpu-policy"

  autoscaling_group_name = aws_autoscaling_group.app.name

  policy_type = "TargetTrackingScaling"

  target_tracking_configuration {

    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 60.0
  }
}