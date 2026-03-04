variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}

variable "app_name" {
  type        = string
  description = "Application name for AWS resources"
  default     = "cicd-pipeline-app"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t3.micro"
}

variable "key_pair_name" {
  type        = string
  description = "Existing EC2 key pair name"
}

variable "expected_account_id" {
  type        = string
  description = "AWS account ID allowed for deployments"
  default     = "759371407233"
}
