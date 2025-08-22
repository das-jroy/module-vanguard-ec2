# InfraWeave Platform Integration Variables
# These variables are automatically provided by the InfraWeave platform during deployment

variable "INFRAWEAVE_DEPLOYMENT_ID" {
  description = "InfraWeave deployment identifier for tracking and management"
  type        = string
  default     = "N/A"
}

variable "INFRAWEAVE_ENVIRONMENT" {
  description = "InfraWeave environment context (dev, staging, prod)"
  type        = string
  default     = "N/A"
}

variable "INFRAWEAVE_REFERENCE" {
  description = "InfraWeave module reference URL for source tracking"
  type        = string
  default     = "N/A"
}

variable "INFRAWEAVE_MODULE_VERSION" {
  description = "Version of the InfraWeave module being deployed"
  type        = string
  default     = "N/A"
}

variable "INFRAWEAVE_MODULE_TYPE" {
  description = "Type classification of the InfraWeave module"
  type        = string
  default     = "compute"
}

variable "INFRAWEAVE_MODULE_TRACK" {
  description = "InfraWeave module track (stable, dev, experimental)"
  type        = string
  default     = "stable"
}

variable "INFRAWEAVE_DRIFT_DETECTION" {
  description = "Whether drift detection is enabled for this deployment"
  type        = string
  default     = "enabled"
}

variable "INFRAWEAVE_DRIFT_DETECTION_INTERVAL" {
  description = "Interval for drift detection checks"
  type        = string
  default     = "24h"
}

# Git Integration Variables
variable "INFRAWEAVE_GIT_COMMITTER_EMAIL" {
  description = "Email of the git committer for deployment tracking"
  type        = string
  default     = "N/A"
}

variable "INFRAWEAVE_GIT_COMMITTER_NAME" {
  description = "Name of the git committer for deployment tracking"
  type        = string
  default     = "N/A"
}

variable "INFRAWEAVE_GIT_ACTOR_USERNAME" {
  description = "Username of the git actor who triggered the deployment"
  type        = string
  default     = "N/A"
}

variable "INFRAWEAVE_GIT_ACTOR_PROFILE_URL" {
  description = "Profile URL of the git actor for reference"
  type        = string
  default     = "N/A"
}

variable "INFRAWEAVE_GIT_REPOSITORY_NAME" {
  description = "Name of the git repository containing the module"
  type        = string
  default     = "N/A"
}

variable "INFRAWEAVE_GIT_REPOSITORY_PATH" {
  description = "Path within the git repository to the module"
  type        = string
  default     = "N/A"
}

variable "INFRAWEAVE_GIT_COMMIT_SHA" {
  description = "Git commit SHA for deployment traceability"
  type        = string
  default     = "N/A"
}
