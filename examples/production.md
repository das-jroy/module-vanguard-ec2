# Production EC2 Instance Example

This example demonstrates a production-ready EC2 instance with enhanced monitoring, additional storage, and comprehensive security.

## Usage

```hcl
module "ec2_production" {
  source = "../src"

  name        = "prod-web-server"
  environment = "prod"
  ami_id      = "ami-0abcdef1234567890"  # Replace with actual AMI ID
  vpc_name    = "production-vpc"

  # Override production defaults if needed
  instance_type    = "m5.large"
  root_volume_size = 100

  # Enhanced monitoring
  enable_cloudwatch_alarms = true
  detailed_monitoring      = true
  alarm_sns_topic_arn     = "arn:aws:sns:us-east-1:123456789012:alerts"

  # Additional storage for application data
  ebs_volumes = [
    {
      device_name           = "/dev/sdf"
      volume_type           = "gp3"
      volume_size           = 500
      delete_on_termination = false
    },
    {
      device_name           = "/dev/sdg"
      volume_type           = "gp3"
      volume_size           = 200
      delete_on_termination = true
    }
  ]

  # Comprehensive tagging
  tags = {
    Application = "WebServer"
    Team        = "Infrastructure"
    CostCenter  = "Production"
    Backup      = "Required"
  }
}
```

## SNS Topic for Alerts

```hcl
resource "aws_sns_topic" "alerts" {
  name = "ec2-alerts"
}

resource "aws_sns_topic_subscription" "email_alerts" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = "alerts@company.com"
}
```

## Outputs

```hcl
output "instance_id" {
  value = module.ec2_production.instance_id
}

output "instance_arn" {
  value = module.ec2_production.instance_arn
}

output "ebs_volume_ids" {
  value = module.ec2_production.ebs_volume_ids
}

output "cloudwatch_alarms" {
  value = {
    cpu_alarm    = module.ec2_production.cloudwatch_cpu_alarm_arn
    status_alarm = module.ec2_production.cloudwatch_status_alarm_arn
  }
}
```

## Features Demonstrated

- Production environment configuration with larger instances
- Custom instance type and storage overrides
- Multiple additional EBS volumes with different configurations
- Enhanced monitoring with detailed CloudWatch metrics
- SNS integration for alarm notifications
- Comprehensive tagging strategy
- Data persistence with non-deletable volumes
