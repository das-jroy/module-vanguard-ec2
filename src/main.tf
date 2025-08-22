terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# VPC Discovery for dynamic subnet selection
data "aws_vpc" "vpc" {
  count = var.vpc_name != "" ? 1 : 0
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}

data "aws_subnets" "private_subnets" {
  count = var.vpc_name != "" ? 1 : 0
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.vpc[0].id]
  }
  filter {
    name   = "tag:Name"
    values = ["*private*"]
  }
}

# Environment-based configuration
locals {
  environment_config = {
    dev = {
      instance_type    = "t3.micro"
      root_volume_size = 20
      monitoring       = false
    }
    staging = {
      instance_type    = "m5.large"
      root_volume_size = 40
      monitoring       = true
    }
    prod = {
      instance_type    = "m5.xlarge"
      root_volume_size = 80
      monitoring       = true
    }
  }

  config = local.environment_config[var.environment]

  # Intelligent subnet selection
  subnet_id = var.subnet_id != "" ? var.subnet_id : (
    var.vpc_name != "" ? try(data.aws_subnets.private_subnets[0].ids[0], "") : ""
  )

  # Enhanced tagging with InfraWeave integration
  final_tags = merge(
    {
      ManagedBy   = "Terraform"
      Module      = "ec2"
      Environment = var.environment
      Compliance  = "CIS-AWS-2.0_NIST-800-53"
      CostCenter  = "Compute"
    },
    var.tags,
    var.INFRAWEAVE_DEPLOYMENT_ID != "N/A" ? {
      INFRAWEAVE_DEPLOYMENT_ID   = var.INFRAWEAVE_DEPLOYMENT_ID
      INFRAWEAVE_ENVIRONMENT     = var.INFRAWEAVE_ENVIRONMENT
      INFRAWEAVE_MODULE_VERSION  = var.INFRAWEAVE_MODULE_VERSION
      INFRAWEAVE_REFERENCE       = var.INFRAWEAVE_REFERENCE
      INFRAWEAVE_DRIFT_DETECTION = var.INFRAWEAVE_DRIFT_DETECTION
      INFRAWEAVE_GIT_COMMIT_SHA  = var.INFRAWEAVE_GIT_COMMIT_SHA
      INFRAWEAVE_GIT_REPOSITORY  = var.INFRAWEAVE_GIT_REPOSITORY_NAME
    } : {}
  )
}

# IAM Role for EC2 Instance
resource "aws_iam_role" "ec2_role" {
  count = var.create_iam_role ? 1 : 0
  name  = "${var.name}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = local.final_tags
}

resource "aws_iam_instance_profile" "ec2_profile" {
  count = var.create_iam_role ? 1 : 0
  name  = "${var.name}-ec2-profile"
  role  = aws_iam_role.ec2_role[0].name

  tags = local.final_tags
}

# Security Group
resource "aws_security_group" "ec2_sg" {
  count       = var.create_security_group ? 1 : 0
  name        = "${var.name}-ec2-sg"
  description = "Security group for EC2 instance ${var.name}"
  vpc_id      = var.vpc_name != "" ? data.aws_vpc.vpc[0].id : var.vpc_id

  # Default egress rule
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH access (if enabled)
  dynamic "ingress" {
    for_each = var.enable_ssh ? [1] : []
    content {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = var.ssh_cidr_blocks
    }
  }

  tags = local.final_tags
}

# KMS Key for EBS encryption
resource "aws_kms_key" "ebs_key" {
  count                   = var.enable_ebs_encryption ? 1 : 0
  description             = "KMS key for EBS encryption - ${var.name}"
  deletion_window_in_days = 7

  tags = local.final_tags
}

resource "aws_kms_alias" "ebs_key_alias" {
  count         = var.enable_ebs_encryption ? 1 : 0
  name          = "alias/${var.name}-ebs-key"
  target_key_id = aws_kms_key.ebs_key[0].key_id
}

# EC2 Instance
resource "aws_instance" "ec2" {
  ami                    = var.ami_id
  instance_type          = var.instance_type != "" ? var.instance_type : local.config.instance_type
  key_name               = var.key_name
  subnet_id              = local.subnet_id
  vpc_security_group_ids = var.create_security_group ? [aws_security_group.ec2_sg[0].id] : var.security_group_ids
  iam_instance_profile   = var.create_iam_role ? aws_iam_instance_profile.ec2_profile[0].name : var.iam_instance_profile

  # Root volume configuration
  root_block_device {
    volume_type           = var.root_volume_type
    volume_size           = var.root_volume_size != 0 ? var.root_volume_size : local.config.root_volume_size
    encrypted             = var.enable_ebs_encryption
    kms_key_id            = var.enable_ebs_encryption ? aws_kms_key.ebs_key[0].arn : null
    delete_on_termination = var.root_volume_delete_on_termination

    tags = merge(
      local.final_tags,
      {
        Name = "${var.name}-root-volume"
      }
    )
  }

  # Additional EBS volumes
  dynamic "ebs_block_device" {
    for_each = var.ebs_volumes
    content {
      device_name           = ebs_block_device.value.device_name
      volume_type           = ebs_block_device.value.volume_type
      volume_size           = ebs_block_device.value.volume_size
      encrypted             = var.enable_ebs_encryption
      kms_key_id            = var.enable_ebs_encryption ? aws_kms_key.ebs_key[0].arn : null
      delete_on_termination = ebs_block_device.value.delete_on_termination

      tags = merge(
        local.final_tags,
        {
          Name = "${var.name}-${ebs_block_device.value.device_name}"
        }
      )
    }
  }

  # Instance monitoring
  monitoring = var.detailed_monitoring != null ? var.detailed_monitoring : local.config.monitoring

  # User data
  user_data = var.user_data

  # Disable IMDSv1 for security
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tags = merge(
    local.final_tags,
    {
      Name = var.name
    }
  )
}

# CloudWatch Alarms for monitoring
resource "aws_cloudwatch_metric_alarm" "cpu_utilization" {
  count               = var.enable_cloudwatch_alarms ? 1 : 0
  alarm_name          = "${var.name}-cpu-utilization"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "120"
  statistic           = "Average"
  threshold           = var.cpu_alarm_threshold
  alarm_description   = "This metric monitors ec2 cpu utilization"
  alarm_actions       = var.alarm_sns_topic_arn != "" ? [var.alarm_sns_topic_arn] : []

  dimensions = {
    InstanceId = aws_instance.ec2.id
  }

  tags = local.final_tags
}

resource "aws_cloudwatch_metric_alarm" "status_check" {
  count               = var.enable_cloudwatch_alarms ? 1 : 0
  alarm_name          = "${var.name}-status-check"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "StatusCheckFailed"
  namespace           = "AWS/EC2"
  period              = "60"
  statistic           = "Maximum"
  threshold           = "0"
  alarm_description   = "This metric monitors ec2 status check"
  alarm_actions       = var.alarm_sns_topic_arn != "" ? [var.alarm_sns_topic_arn] : []

  dimensions = {
    InstanceId = aws_instance.ec2.id
  }

  tags = local.final_tags
}
