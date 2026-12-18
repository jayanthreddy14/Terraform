output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "ec2_instance_id" {
  value = module.ec2.instance_id
}

output "ec2_private_ip" {
  value = module.ec2.private_ip
}

output "asg_name" {

  value = module.asg.asg_name
}

output "asg_arn" {

  value = module.asg.asg_arn
}

output "launch_template_id" {

  value = module.asg.launch_template_id
}

output "asg_security_group_id" {

  value = module.asg.security_group_id
}