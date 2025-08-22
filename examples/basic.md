# Basic EC2 Instance Example

This example demonstrates a basic EC2 instance deployment suitable for development environments.

## Usage

```hcl
module "ec2_basic" {
  source = "../src"

  name        = "my-dev-instance"
  environment = "dev"
  ami_id      = "ami-0abcdef1234567890"  # Replace with actual AMI ID
  vpc_name    = "my-vpc"

  # Enable SSH access for development
  enable_ssh         = true
  ssh_cidr_blocks    = ["10.0.0.0/8"]

  # Basic monitoring
  enable_cloudwatch_alarms = true

  tags = {
    Project = "MyProject"
    Owner   = "DevTeam"
  }
}
```

## Outputs

```hcl
output "instance_id" {
  value = module.ec2_basic.instance_id
}

output "private_ip" {
  value = module.ec2_basic.private_ip
}

output "security_group_id" {
  value = module.ec2_basic.security_group_id
}
```

## Features Demonstrated

- Environment-based configuration (automatically uses dev defaults)
- VPC discovery by name
- Automatic subnet selection from private subnets
- Basic security group with SSH access
- IAM role creation for future extensibility
- EBS encryption enabled by default
- CloudWatch monitoring setup
