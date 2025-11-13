
# variables.tf
variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "webserver-demo"
}

variable "instance_type" {
  description = "EC2 instance type for Linux server"
  type        = string
  default     = "t3.micro"
}

variable "windows_instance_type" {
  description = "EC2 instance type for Windows server"
  type        = string
  default     = "t3.micro"
}

variable "public_key_path" {
  description = "Path to SSH public key"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}