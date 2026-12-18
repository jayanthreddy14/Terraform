module "vpc" {

  source = "../../modules/vpc"

  project_name = var.project_name

  environment = var.environment

  vpc_cidr = var.vpc_cidr

  public_subnets = var.public_subnets

  private_subnets = var.private_subnets
}



module "ec2" {

  source = "../../modules/ec2"

  project_name = var.project_name

  environment = var.environment

  vpc_id = module.vpc.vpc_id

  subnet_id = module.vpc.private_subnet_ids["ap-south-1a"]

  instance_type = var.instance_type
}

module "asg" {

  source = "../../modules/asg"

  project_name = var.project_name

  environment = var.environment

  # Values received from VPC module

  vpc_id = module.vpc.vpc_id

  subnet_ids = values(
    module.vpc.private_subnet_ids
  )

  # EC2 configuration

  instance_type = var.instance_type

  # ASG configuration

  min_size = var.min_size

  max_size = var.max_size

  desired_capacity = var.desired_capacity
  
}

module "terraform_state_s3" {

  source = "../modules/s3"

  bucket_name = var.bucket_name

  environment = var.environment

  project_name = var.project_name
}