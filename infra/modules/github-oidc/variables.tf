variable "name" {
  description = "Prefix for resource names"
  type        = string
}

variable "github_repo" {
  description = "owner/repo allowed to assume the deploy role"
  type        = string
}

variable "branch" {
  description = "Only workflows running on this branch may deploy"
  type        = string
  default     = "master"
}

variable "ecr_repository_arn" {
  type = string
}

variable "ecs_service_arn" {
  type = string
}

variable "task_execution_role_arn" {
  description = "Role the deploy may pass to new task definitions"
  type        = string
}
