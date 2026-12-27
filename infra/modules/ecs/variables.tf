variable "name" {
  description = "Prefix for resource names"
  type        = string
}

variable "region" {
  description = "Region for the CloudWatch log driver"
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Subnets for the tasks (public: tasks get a public IP to reach ECR)"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Only this security group may reach the tasks"
  type        = string
}

variable "target_group_arn" {
  type = string
}

variable "container_port" {
  type = number
}

variable "cpu" {
  description = "Fargate task CPU units (256 = 0.25 vCPU)"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Fargate task memory in MiB"
  type        = number
  default     = 512
}

variable "min_tasks" {
  type    = number
  default = 2
}

variable "max_tasks" {
  type    = number
  default = 4
}

variable "cpu_target_percent" {
  description = "Average CPU the autoscaling policy keeps the service at"
  type        = number
  default     = 50
}
