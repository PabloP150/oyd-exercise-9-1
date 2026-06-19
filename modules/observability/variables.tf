variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
}

# Commented out per instructor guidance — ALB alarms are disabled (no ALB).
# variable "alb_arn_suffix" {
#   description = "ARN suffix of the ALB used as the LoadBalancer dimension"
#   type        = string
# }

variable "notification_email" {
  description = "Email address subscribed to the SNS alerts topic and the budget"
  type        = string
}

variable "log_retention_days" {
  description = "Days to retain log group entries"
  type        = number
  default     = 14
}

variable "monthly_budget_usd" {
  description = "Monthly budget ceiling in USD"
  type        = number
  default     = 25
}

variable "estimated_charges_threshold" {
  description = "USD amount that triggers the EstimatedCharges alarm"
  type        = number
  default     = 10
}
