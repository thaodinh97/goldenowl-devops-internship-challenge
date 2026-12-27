variable "region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-southeast-1"
}

variable "project" {
  description = "Prefix for every resource name"
  type        = string
  default     = "goldenowl"
}

variable "github_repo" {
  description = "owner/repo allowed to deploy through GitHub OIDC"
  type        = string
  default     = "thaodinh97/goldenowl-devops-internship-challenge"
}

variable "min_tasks" {
  description = "Minimum number of running tasks"
  type        = number
  default     = 2
}

variable "max_tasks" {
  description = "Maximum number of running tasks under load"
  type        = number
  default     = 4
}
