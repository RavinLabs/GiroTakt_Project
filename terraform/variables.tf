variable "aws_region" {
  description = "Primary AWS region (eu-central-1 Frankfurt for EU/GDPR compliance)"
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Project prefix for naming AWS resources"
  type        = string
  default     = "GiroTakt"
}

variable "environment" {
  description = "Deployment environment label"
  type        = string
  default     = "poc"
}

variable "vpc_cidr" {
  description = "CIDR block for the GiroTakt VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "alert_email" {
  description = "Email address for CloudWatch, Security, and AWS Budget alerts"
  type        = string
}

variable "budget_limit_usd" {
  description = "Monthly AWS budget alert cap in USD (stays within $1 task requirement)"
  type        = string
  default     = "1.0"
}

# ---------------------------------------------------------------------------
# Cost-Control Feature Flags (ALL PAID RESOURCES DEFAULT TO FALSE)
# Toggle true ONLY in target production or brief testing windows!
# ---------------------------------------------------------------------------

variable "enable_nat_gateway" {
  description = "PAID (~$32+/mo per AZ). Keep false for $1 Free-Tier PoC."
  type        = bool
  default     = false
}

variable "enable_guardduty" {
  description = "30-day free trial (then paid). Enable briefly in Weeks 9-10 for screenshots, then disable."
  type        = bool
  default     = false
}

variable "enable_macie" {
  description = "30-day free trial (then paid). Enable briefly in Weeks 9-10 for screenshots, then disable."
  type        = bool
  default     = false
}

variable "enable_compute_ec2" {
  description = "Optional Free-Tier t3.micro demo instance (750 hrs/mo for 12 months). Set false if using Lambda only."
  type        = bool
  default     = false
}
