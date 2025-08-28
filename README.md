# Vanguard AWS EC2 Terraform Module

[![Test Module](https://github.com/your-org/module-vanguard-ec2/actions/workflows/test.yaml/badge.svg)](https://github.com/your-org/module-vanguard-ec2/actions/workflows/test.yaml)
[![Publish Module](https://github.com/your-org/module-vanguard-ec2/actions/workflows/publish-module.yaml/badge.svg)](https://github.com/your-org/module-vanguard-ec2/actions/workflows/publish-module.yaml)

Enterprise-grade AWS EC2 Terraform module with comprehensive security, monitoring, and InfraWeave platform integration.

## ✨ Features

- **🔍 VPC Discovery**: Intelligent VPC and subnet discovery by name
- **🏗️ Environment-Based Scaling**: Automatic configuration based on environment (dev/staging/prod)
- **🔒 Enhanced Security**: IAM roles, security groups, and EBS encryption with KMS
- **📊 Comprehensive Monitoring**: CloudWatch alarms and detailed monitoring
- **🏷️ Smart Tagging**: Compliance-ready tagging with InfraWeave integration
- **💾 Flexible Storage**: Configurable root and additional EBS volumes
- **🌐 InfraWeave Integration**: Full platform integration for deployment tracking

## 🚀 Quick Start

```hcl
module "my_ec2" {
  source = "github.com/your-org/module-vanguard-ec2//src"

  name        = "my-instance"
  environment = "dev"
  ami_id      = "ami-0abcdef1234567890"
  vpc_name    = "my-vpc"
  
  enable_ssh      = true
  ssh_cidr_blocks = ["10.0.0.0/8"]
}
```

## 📋 Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | ~> 5.0 |

## 🔧 Environment-Based Configuration

The module automatically applies environment-specific defaults:

| Environment | Instance Type | Root Volume | Monitoring |
|-------------|---------------|-------------|------------|
| dev         | t3.micro      | 20 GB       | Basic      |
| staging     | m5.large      | 40 GB       | Detailed   |
| prod        | m5.xlarge     | 80 GB       | Detailed   |

## 📖 Examples

### Basic Development Instance
```hcl
module "dev_instance" {
  source = "github.com/your-org/module-vanguard-ec2//src"

  name        = "dev-web-server"
  environment = "dev"
  ami_id      = "ami-0abcdef1234567890"
  vpc_name    = "development-vpc"
  
  enable_ssh         = true
  ssh_cidr_blocks    = ["10.0.0.0/8"]
  
  tags = {
    Project = "WebApp"
    Team    = "Development"
  }
}
```

### Production Instance with Additional Storage
```hcl
module "prod_instance" {
  source = "github.com/your-org/module-vanguard-ec2//src"

  name        = "prod-web-server"
  environment = "prod"
  ami_id      = "ami-0abcdef1234567890"
  vpc_name    = "production-vpc"
  
  # Override defaults for production
  instance_type    = "m5.2xlarge"
  root_volume_size = 200
  
  # Additional application storage
  ebs_volumes = [
    {
      device_name           = "/dev/sdf"
      volume_type           = "gp3"
      volume_size           = 1000
      delete_on_termination = false
    }
  ]
  
  # Enhanced monitoring
  enable_cloudwatch_alarms = true
  alarm_sns_topic_arn     = aws_sns_topic.alerts.arn
  
  tags = {
    Application = "WebServer"
    Environment = "Production"
    Backup      = "Required"
  }
}
```

### Custom Security Configuration
```hcl
module "secure_instance" {
  source = "github.com/your-org/module-vanguard-ec2//src"

  name        = "secure-instance"
  environment = "prod"
  ami_id      = "ami-0abcdef1234567890"
  vpc_name    = "secure-vpc"
  
  # Use existing security resources
  create_security_group = false
  security_group_ids    = ["sg-0123456789abcdef0"]
  
  create_iam_role      = false
  iam_instance_profile = "custom-ec2-profile"
  
  # Ensure encryption
  enable_ebs_encryption = true
}
```

## 📊 Inputs

### Core Configuration
| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name for the EC2 instance and associated resources | `string` | n/a | yes |
| environment | Environment name (dev, staging, prod) | `string` | n/a | yes |
| ami_id | AMI ID for the EC2 instance | `string` | n/a | yes |

### Networking
| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| vpc_name | Name of the VPC to discover (preferred) | `string` | `""` | no |
| vpc_id | VPC ID (used if vpc_name not provided) | `string` | `""` | no |
| subnet_id | Specific subnet ID (overrides discovery) | `string` | `""` | no |

### Security
| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| enable_ssh | Whether to allow SSH access | `bool` | `false` | no |
| ssh_cidr_blocks | CIDR blocks for SSH access | `list(string)` | `["10.0.0.0/8"]` | no |
| create_security_group | Whether to create security group | `bool` | `true` | no |
| security_group_ids | Existing security group IDs | `list(string)` | `[]` | no |

### Storage
| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| enable_ebs_encryption | Enable EBS encryption with KMS | `bool` | `true` | no |
| root_volume_size | Root volume size in GB | `number` | `0` | no |
| ebs_volumes | Additional EBS volumes | `list(object)` | `[]` | no |

[See complete input documentation](docs/inputs.md)

## 📤 Outputs

### Instance Information
| Name | Description |
|------|-------------|
| instance_id | ID of the EC2 instance |
| instance_arn | ARN of the EC2 instance |
| public_ip | Public IP address |
| private_ip | Private IP address |

### Security Resources
| Name | Description |
|------|-------------|
| security_group_id | ID of created security group |
| iam_role_arn | ARN of created IAM role |

### Storage Resources
| Name | Description |
|------|-------------|
| root_volume_id | ID of root EBS volume |
| ebs_volume_ids | IDs of additional EBS volumes |
| kms_key_arn | ARN of encryption KMS key |

[See complete output documentation](docs/outputs.md)

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         VPC                                 │
│  ┌─────────────────────────────────────────────────────┐   │
│  │                Private Subnet                        │   │
│  │  ┌─────────────────────────────────────────────┐    │   │
│  │  │              EC2 Instance                   │    │   │
│  │  │  ┌─────────────┐  ┌─────────────────────┐  │    │   │
│  │  │  │ Root Volume │  │   Additional EBS    │  │    │   │
│  │  │  │ (Encrypted) │  │   Volumes           │  │    │   │
│  │  │  └─────────────┘  │   (Encrypted)       │  │    │   │
│  │  │                   └─────────────────────┘  │    │   │
│  │  └─────────────────────────────────────────────┘    │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                             │
│  ┌─────────────────┐  ┌─────────────────┐                 │
│  │ Security Group  │  │   IAM Role      │                 │
│  │                 │  │   & Profile     │                 │
│  └─────────────────┘  └─────────────────┘                 │
└─────────────────────────────────────────────────────────────┘

External Resources:
┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐
│   KMS Key       │  │   CloudWatch    │  │   SNS Topic     │
│  (Encryption)   │  │    Alarms       │  │   (Alerts)      │
└─────────────────┘  └─────────────────┘  └─────────────────┘
```

## 🔍 VPC Discovery

The module intelligently discovers your VPC and subnets:

1. **VPC Discovery**: Uses `vpc_name` tag to find your VPC
2. **Subnet Selection**: Automatically selects private subnets
3. **Fallback Options**: Can use explicit `vpc_id` and `subnet_id` if needed

```hcl
# Automatic discovery (recommended)
vpc_name = "my-production-vpc"

# Manual specification (fallback)
vpc_id    = "vpc-12345678"
subnet_id = "subnet-87654321"
```

## 📊 Monitoring & Alerting

### CloudWatch Alarms
- **CPU Utilization**: Alerts when CPU > 80% (configurable)
- **Status Check**: Alerts on instance status failures
- **Custom Thresholds**: Configurable alarm thresholds

### SNS Integration
```hcl
resource "aws_sns_topic" "ec2_alerts" {
  name = "ec2-monitoring-alerts"
}

module "monitored_instance" {
  source = "github.com/your-org/module-ec2//src"
  
  # ... other configuration
  
  enable_cloudwatch_alarms = true
  alarm_sns_topic_arn     = aws_sns_topic.ec2_alerts.arn
  cpu_alarm_threshold     = 70  # Custom threshold
}
```

## 🔒 Security Features

### Encryption
- **EBS Volumes**: Encrypted with dedicated KMS key
- **In-Transit**: IMDSv2 enforced for metadata service
- **Key Management**: Automatic KMS key creation and rotation

### Access Control
- **IAM Roles**: Least-privilege IAM roles for EC2
- **Security Groups**: Restrictive network access rules
- **SSH Access**: Configurable SSH access with CIDR restrictions

### Compliance
- **CIS Benchmarks**: Follows CIS AWS Foundation Benchmark
- **NIST Controls**: Implements NIST 800-53 security controls
- **Automated Tagging**: Compliance-ready resource tagging

## 🏷️ Tagging Strategy

All resources are tagged with:

### Standard Tags
- `ManagedBy`: Terraform
- `Module`: ec2
- `Environment`: Environment name
- `Compliance`: CIS-AWS-2.0_NIST-800-53

### InfraWeave Integration Tags
- Deployment tracking and metadata
- Git commit and repository information
- Drift detection configuration

### Custom Tags
Add your own tags via the `tags` variable:

```hcl
tags = {
  Project     = "MyApplication"
  Team        = "Infrastructure"
  CostCenter  = "Engineering"
  Owner       = "john.doe@company.com"
}
```

## 🧪 Testing

### Local Testing
```bash
# Install dependencies
cd tests
pip install -r requirements.txt

# Run tests
python -m pytest test_create_destroy.py -v
```

### CI/CD Testing
The module includes comprehensive CI/CD testing with:
- **TFLint**: Terraform best practices validation
- **Checkov**: Security and compliance scanning
- **TFSec**: Security analysis
- **Integration Tests**: Real AWS resource validation

## 🚀 CI/CD Integration

### GitHub Actions
The module includes ready-to-use GitHub Actions workflows:

- **`test.yaml`**: Runs on every push/PR with security scanning
- **`publish-module.yaml`**: Publishes module on version tags

### InfraWeave Platform
Full integration with InfraWeave platform for:
- Automated deployment tracking
- Drift detection and remediation
- Cost optimization recommendations
- Security compliance monitoring

## 📚 Additional Documentation

- [Complete Input Reference](docs/inputs.md)
- [Complete Output Reference](docs/outputs.md)
- [Security Considerations](docs/security.md)
- [Troubleshooting Guide](docs/troubleshooting.md)
- [Migration Guide](docs/migration.md)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## 📄 License

This module is licensed under the MIT License. See [LICENSE](LICENSE) for details.

## 🆘 Support

- **Issues**: Report bugs via GitHub Issues
- **Documentation**: Check the docs/ directory
- **Community**: Join our Slack channel for discussions

---

**InfraWeave Platform Integration**: This module is optimized for use with the InfraWeave platform but can be used standalone with any Terraform workflow.
