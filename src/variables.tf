# Core EC2 Configuration
variable "name" {
  description = "Name for the EC2 instance and associated resources"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "Instance type for the EC2 instance (overrides environment default if specified)"
  type        = string
  default     = ""
}

variable "key_name" {
  description = "Key pair name for SSH access"
  type        = string
  default     = ""
}

# Networking Configuration
variable "vpc_id" {
  description = "VPC ID where the instance will be created (used if vpc_name is not provided)"
  type        = string
  default     = ""
}

variable "vpc_name" {
  description = "Name of the VPC to discover (preferred over vpc_id)"
  type        = string
  default     = ""
}

variable "subnet_id" {
  description = "Subnet ID where the instance will be created (overrides VPC discovery if specified)"
  type        = string
  default     = ""
}

variable "security_group_ids" {
  description = "List of security group IDs to attach to the instance (used if create_security_group is false)"
  type        = list(string)
  default     = []
}

variable "create_security_group" {
  description = "Whether to create a new security group for the instance"
  type        = bool
  default     = true
}

# SSH Configuration
variable "enable_ssh" {
  description = "Whether to allow SSH access to the instance"
  type        = bool
  default     = false
}

variable "ssh_cidr_blocks" {
  description = "CIDR blocks allowed for SSH access"
  type        = list(string)
  default     = ["10.0.0.0/8"]
}

# IAM Configuration
variable "create_iam_role" {
  description = "Whether to create an IAM role for the instance"
  type        = bool
  default     = true
}

variable "iam_instance_profile" {
  description = "IAM instance profile name (used if create_iam_role is false)"
  type        = string
  default     = ""
}

# Storage Configuration
variable "root_volume_type" {
  description = "Type of root volume (gp3, gp2, io1, io2)"
  type        = string
  default     = "gp3"
}

variable "root_volume_size" {
  description = "Size of root volume in GB (overrides environment default if specified)"
  type        = number
  default     = 0
}

variable "root_volume_delete_on_termination" {
  description = "Whether to delete root volume on instance termination"
  type        = bool
  default     = true
}

variable "enable_ebs_encryption" {
  description = "Whether to encrypt EBS volumes with KMS"
  type        = bool
  default     = true
}

variable "ebs_volumes" {
  description = "List of additional EBS volumes to attach"
  type = list(object({
    device_name           = string
    volume_type           = string
    volume_size           = number
    delete_on_termination = bool
  }))
  default = []
}

# Monitoring Configuration
variable "detailed_monitoring" {
  description = "Whether to enable detailed monitoring (overrides environment default if specified)"
  type        = bool
  default     = null
}

variable "enable_cloudwatch_alarms" {
  description = "Whether to create CloudWatch alarms for monitoring"
  type        = bool
  default     = true
}

variable "cpu_alarm_threshold" {
  description = "CPU utilization threshold for CloudWatch alarm"
  type        = number
  default     = 80
}

variable "alarm_sns_topic_arn" {
  description = "SNS topic ARN for alarm notifications"
  type        = string
  default     = ""
}

# User Data
variable "user_data" {
  description = "User data script for instance initialization"
  type        = string
  default     = ""
}

# Tagging
variable "tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}
