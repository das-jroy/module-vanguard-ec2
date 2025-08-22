# EC2 Instance Outputs
output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.ec2.id
}

output "instance_arn" {
  description = "ARN of the EC2 instance"
  value       = aws_instance.ec2.arn
}

output "instance_state" {
  description = "State of the EC2 instance"
  value       = aws_instance.ec2.instance_state
}

output "public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.ec2.public_ip
}

output "private_ip" {
  description = "Private IP address of the EC2 instance"
  value       = aws_instance.ec2.private_ip
}

output "public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = aws_instance.ec2.public_dns
}

output "private_dns" {
  description = "Private DNS name of the EC2 instance"
  value       = aws_instance.ec2.private_dns
}

# Security Group Outputs
output "security_group_id" {
  description = "ID of the created security group"
  value       = var.create_security_group ? aws_security_group.ec2_sg[0].id : null
}

output "security_group_arn" {
  description = "ARN of the created security group"
  value       = var.create_security_group ? aws_security_group.ec2_sg[0].arn : null
}

# IAM Outputs
output "iam_role_arn" {
  description = "ARN of the created IAM role"
  value       = var.create_iam_role ? aws_iam_role.ec2_role[0].arn : null
}

output "iam_role_name" {
  description = "Name of the created IAM role"
  value       = var.create_iam_role ? aws_iam_role.ec2_role[0].name : null
}

output "iam_instance_profile_arn" {
  description = "ARN of the created IAM instance profile"
  value       = var.create_iam_role ? aws_iam_instance_profile.ec2_profile[0].arn : null
}

output "iam_instance_profile_name" {
  description = "Name of the created IAM instance profile"
  value       = var.create_iam_role ? aws_iam_instance_profile.ec2_profile[0].name : null
}

# Storage Outputs
output "root_volume_id" {
  description = "ID of the root EBS volume"
  value       = aws_instance.ec2.root_block_device[0].volume_id
}

output "ebs_volume_ids" {
  description = "IDs of additional EBS volumes"
  value       = [for ebs in aws_instance.ec2.ebs_block_device : ebs.volume_id]
}

output "kms_key_id" {
  description = "ID of the KMS key used for EBS encryption"
  value       = var.enable_ebs_encryption ? aws_kms_key.ebs_key[0].id : null
}

output "kms_key_arn" {
  description = "ARN of the KMS key used for EBS encryption"
  value       = var.enable_ebs_encryption ? aws_kms_key.ebs_key[0].arn : null
}

# Network Outputs
output "subnet_id" {
  description = "ID of the subnet where the instance is deployed"
  value       = aws_instance.ec2.subnet_id
}

output "vpc_id" {
  description = "ID of the VPC where the instance is deployed"
  value       = var.vpc_name != "" ? data.aws_vpc.vpc[0].id : var.vpc_id
}

# Monitoring Outputs
output "cloudwatch_cpu_alarm_arn" {
  description = "ARN of the CPU utilization CloudWatch alarm"
  value       = var.enable_cloudwatch_alarms ? aws_cloudwatch_metric_alarm.cpu_utilization[0].arn : null
}

output "cloudwatch_status_alarm_arn" {
  description = "ARN of the status check CloudWatch alarm"
  value       = var.enable_cloudwatch_alarms ? aws_cloudwatch_metric_alarm.status_check[0].arn : null
}

# Configuration Outputs
output "environment_config" {
  description = "Applied environment configuration"
  value       = local.config
}

output "applied_tags" {
  description = "All tags applied to the instance"
  value       = local.final_tags
}
