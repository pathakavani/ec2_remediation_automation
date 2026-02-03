variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "email_subscription" {
  description = "email address to subscribe to the SNS topic (confirm via email)."
  type        = string
}

variable "dry_run" {
  description = "if true, lambda function will skip reboot and only notify."
  type        = bool
  default     = true
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}
