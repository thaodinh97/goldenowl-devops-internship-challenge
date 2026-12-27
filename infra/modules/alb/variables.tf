variable "name" {
  description = "Prefix for resource names"
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Public subnets in at least 2 AZs"
  type        = list(string)
}

variable "target_port" {
  description = "Port the app containers listen on"
  type        = number
}

variable "health_check_path" {
  type    = string
  default = "/"
}
