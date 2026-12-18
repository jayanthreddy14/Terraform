# Terraform
Terraform for aws infra


overview

Terraform Project Structure in Real-Time DevOps Projects

In real-time DevOps projects, Terraform is commonly organized using modules and separate environments (dev, staging, prod).

Let's understand the project structure using an AWS example involving:

VPC
Subnets
Internet Gateway
NAT Gateway
Security Groups
EC2
Application Load Balancer
RDS
S3
1. Recommended Terraform Project Structure
terraform-project/
│
├── modules/
│   │
│   ├── vpc/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── ec2/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── alb/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── rds/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── security-group/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── environments/
│   │
│   ├── dev/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── terraform.tfvars
│   │   ├── provider.tf
│   │   ├── backend.tf
│   │   └── outputs.tf
│   │
│   ├── staging/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── terraform.tfvars
│   │   ├── provider.tf
│   │   ├── backend.tf
│   │   └── outputs.tf
│   │
│   └── prod/
│       ├── main.tf
│       ├── variables.tf
│       ├── terraform.tfvars
│       ├── provider.tf
│       ├── backend.tf
│       └── outputs.tf
│
├── .gitignore
└── README.md


This is an example architecture, not a mandatory Terraform layout. HashiCorp recommends main.tf, variables.tf, and outputs.tf for reusable modules.

2. Understand the Two Main Directories
A. modules/

Modules contain reusable infrastructure code.

For example:

modules/
├── vpc/
├── ec2/
├── alb/
└── rds/


Suppose your organization needs:

2 EC2 instances in Dev
3 EC2 instances in Staging
5 EC2 instances in Production

You don't need to write EC2 resource definitions separately for every environment.

Instead, create a reusable EC2 module and call it from each environment with different input values.

Terraform modules support this kind of reusable configuration.

B. environments/

Environments define which infrastructure should be created and with what configurations.

For example:

environments/
├── dev/
├── staging/
└── prod/


You might configure:

Configuration	Dev	Production
EC2 instance type	t3.micro	t3.large
Instance count	2	5
VPC CIDR	10.0.0.0/16	10.1.0.0/16
Environment	dev	prod

These are example values, not predefined Terraform settings.

3. What Is the Purpose of Each Terraform File?
File	Purpose
main.tf	Defines resources or calls modules
variables.tf	Declares input variables
terraform.tfvars	Supplies values for variables
outputs.tf	Exposes resource information
provider.tf	Configures AWS provider
backend.tf	Configures remote Terraform state
versions.tf	Specifies Terraform and provider version constraints

Now let's understand with a working example.

4. Create an EC2 Module
File: modules/ec2/variables.tf
variable "ami_id" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "instance_name" {
  type = string
}


Explanation:

The EC2 module accepts three inputs:

AMI ID
EC2 instance type
Instance name

These values will be passed by the environment.

File: modules/ec2/main.tf
resource "aws_instance" "my_ec2" {

  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name = var.instance_name
  }
}


Explanation:

Terraform uses the input variables to create the EC2 instance.

Notice:

instance_type = var.instance_type


We haven't hardcoded t3.micro or t3.large.

This means the same module can create different instance types.

File: modules/ec2/outputs.tf
output "instance_id" {
  value = aws_instance.my_ec2.id
}

output "public_ip" {
  value = aws_instance.my_ec2.public_ip
}


These outputs expose the instance ID and public IP.

5. Call the EC2 Module from the Dev Environment

Now move to:

environments/dev/

File: main.tf
module "ec2" {

  source = "../../modules/ec2"

  ami_id        = var.ami_id
  instance_type = var.instance_type
  instance_name = var.instance_name

}


Important:

source = "../../modules/ec2"


This tells Terraform where the EC2 module exists.

Terraform loads the module from that directory.

File: variables.tf
variable "ami_id" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "instance_name" {
  type = string
}


These variables belong to the Dev root module.

File: terraform.tfvars
ami_id        = "ami-xxxxxxxxxxxxxxxxx"
instance_type = "t3.micro"
instance_name = "dev-server"


Replace the placeholder AMI ID with an actual AMI available in your selected AWS region.

File: provider.tf
provider "aws" {
  region = "ap-south-1"
}

File: outputs.tf
output "ec2_instance_id" {
  value = module.ec2.instance_id
}

output "ec2_public_ip" {
  value = module.ec2.public_ip
}

6. Production Uses the Same Module

Now consider:

environments/prod/

main.tf
module "ec2" {

  source = "../../modules/ec2"

  ami_id        = var.ami_id
  instance_type = var.instance_type
  instance_name = var.instance_name

}


Notice that we are using exactly the same reusable module.

terraform.tfvars
ami_id        = "ami-yyyyyyyyyyyyyyyyy"
instance_type = "t3.large"
instance_name = "prod-server"


The module remains the same.

Only the configuration changes.

Important: Production also needs its own variable declarations, provider configuration, and backend configuration.

This example creates one EC2 instance per environment. To create multiple instances, the module would need additional configuration, such as count or for_each.

7. How Terraform Execution Works

Suppose you execute:

cd terraform-project/environments/dev


Then:

terraform init


Terraform initializes the working directory and downloads required providers and modules.

Next:

terraform validate


This checks the Terraform configuration.

Next:

terraform plan


Terraform calculates the proposed infrastructure changes.

Finally:

terraform apply


Terraform applies the planned changes after approval.

What happens internally?
Terraform loads the Dev environment configuration.
It reads variables from terraform.tfvars.
It loads the EC2 module.
It passes Dev values into that module.
It creates the requested EC2 instance in AWS.
It records the infrastructure in Terraform state.
8. Where Do We Store Terraform State in Production?

In collaborative AWS projects, a common approach is to store Terraform state remotely in Amazon S3.

AWS recommends remote state storage and locking for team collaboration.

environments/dev/backend.tf
terraform {
  backend "s3" {
    bucket       = "my-company-terraform-state"
    key          = "dev/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}


The bucket must already exist, and the Terraform identity needs appropriate S3 permissions.

environments/prod/backend.tf
terraform {
  backend "s3" {
    bucket       = "my-company-terraform-state"
    key          = "prod/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}


Notice the difference:

Dev state:

dev/terraform.tfstate


Production state:

prod/terraform.tfstate


Both environments can use the same S3 bucket while maintaining separate state objects.

use_lockfile = true enables S3 native state locking. Enable bucket versioning for recovery as well.

For stronger production isolation, separate AWS accounts and state buckets can also be appropriate.

9. How Does This Work in a Real DevOps Project?

Imagine your application architecture contains:

Application infrastructure:

VPC
Public and private subnets
NAT Gateway
Application Load Balancer
Private EC2 instances
RDS database

Your DevOps team creates reusable modules:

modules/vpc
modules/ec2
modules/alb
modules/rds


The Dev environment calls these modules with smaller resource configurations.

The Production environment calls the same modules with production-specific configurations.

When developers request a new environment, the DevOps team can use these modules instead of creating resources manually.

Infrastructure changes can be reviewed through Git pull requests and executed through controlled CI/CD pipelines.

10. Terraform Project Structure: Interview Answer

Question: How do you organize Terraform code in real-time projects?

Answer:

"In our Terraform projects, we organize infrastructure code using reusable modules and separate environment directories.

We maintain modules for components like VPC, EC2, load balancers, security groups, and databases.

Each environment, such as Dev, Staging, and Production, has its own root configuration, variables, and backend.

We reuse the same modules across environments but pass different values depending on infrastructure requirements.

For Terraform state management, we use an S3 remote backend with state locking.

We also maintain Terraform code in Git and use CI/CD pipelines for controlled infrastructure deployments."

Important Interview Questions

What is the difference between a root module and a child module?

Root module: The configuration directory where Terraform runs.
Child module: A module called by another module.

Why do we use modules in Terraform?

To reuse infrastructure code and reduce duplication.

Why do we maintain separate environments?

To configure and manage Dev, Staging, and Production independently.

Can Dev and Production use the same module?

Yes. They can pass different input values.

Should Dev and Production share the same Terraform state file?

No. Separate state files provide operational isolation.

Where do we store Terraform state in production?

Common options include an S3 remote backend or HCP Terraform, with appropriate access controls and locking.
My Recommendation for Your DevOps Learning

Since you're learning AWS and Terraform for production DevOps scenarios, focus on these five concepts in order:

Terraform files: main.tf, variables.tf, terraform.tfvars, outputs.tf
Terraform modules: How reusable infrastructure works.
Environment separation: Dev, QA, and Production.
Remote state: S3 backend and state locking.
CI/CD integration: Terraform execution using Jenkins or GitHub Actions.

