# Task 3: the module consumes a second, aliased AWS provider so the billing
# alarm can be created in us-east-1. The alias is supplied by the root module
# through the `providers` map; here we only declare that it is required.
terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = "~> 5.0"
      configuration_aliases = [aws.us_east_1]
    }
  }
}

# -----------------------------------------------------------------------------
# Task 1 - Log group and SNS
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "finapi" {
  name              = "/finapi/dev"
  retention_in_days = var.log_retention_days
}

# NOTE: this topic lives in us-east-1 (via the alias) so the EstimatedCharges
# alarm (Task 3), which AWS forces into us-east-1, can use it as an alarm action.
# CloudWatch requires alarm_actions to be in the SAME region as the alarm.
# (The ALB alarms in Task 2 are commented out, so there is no us-east-2 consumer.)
resource "aws_sns_topic" "alerts" {
  provider = aws.us_east_1
  name     = "finapi-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  provider  = aws.us_east_1
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.notification_email
}

# -----------------------------------------------------------------------------
# Task 2 - HTTP 5xx and latency alarms
# -----------------------------------------------------------------------------
# NOTE: Commented out per instructor guidance — these alarms depend on an
# Application Load Balancer (dimension LoadBalancer = var.alb_arn_suffix) and
# this account has no ALB deployed. Uncomment and set alb_arn_suffix in the
# tfvars once a real ALB exists.
#
# resource "aws_cloudwatch_metric_alarm" "http_5xx" {
#   alarm_name        = "finapi-http-5xx"
#   alarm_description = "ALB target 5xx errors >= 5 over 2 minutes"
#   namespace         = "AWS/ApplicationELB"
#   metric_name       = "HTTPCode_Target_5XX_Count"
#   dimensions = {
#     LoadBalancer = var.alb_arn_suffix
#   }
#   statistic           = "Sum"
#   period              = 60
#   evaluation_periods  = 2
#   threshold           = 5
#   comparison_operator = "GreaterThanOrEqualToThreshold"
#   treat_missing_data  = "notBreaching"
#
#   alarm_actions = [aws_sns_topic.alerts.arn]
#   ok_actions    = [aws_sns_topic.alerts.arn]
# }
#
# resource "aws_cloudwatch_metric_alarm" "latency" {
#   alarm_name        = "finapi-target-response-time"
#   alarm_description = "ALB target response time >= 1s"
#   namespace         = "AWS/ApplicationELB"
#   metric_name       = "TargetResponseTime"
#   dimensions = {
#     LoadBalancer = var.alb_arn_suffix
#   }
#   statistic           = "Average"
#   period              = 60
#   evaluation_periods  = 2
#   threshold           = 1
#   comparison_operator = "GreaterThanOrEqualToThreshold"
#   treat_missing_data  = "notBreaching"
#
#   alarm_actions = [aws_sns_topic.alerts.arn]
#   ok_actions    = [aws_sns_topic.alerts.arn]
# }

# -----------------------------------------------------------------------------
# Task 3 - EstimatedCharges alarm (billing metrics live only in us-east-1)
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "estimated_charges" {
  provider = aws.us_east_1

  alarm_name        = "finapi-estimated-charges"
  alarm_description = "Account EstimatedCharges crossed the configured threshold"
  namespace         = "AWS/Billing"
  metric_name       = "EstimatedCharges"
  dimensions = {
    Currency = "USD"
  }
  statistic           = "Maximum"
  period              = 86400
  evaluation_periods  = 1
  threshold           = var.estimated_charges_threshold
  comparison_operator = "GreaterThanOrEqualToThreshold"
  # Show OK (instead of INSUFFICIENT_DATA) when no billing data is published yet.
  treat_missing_data = "notBreaching"

  alarm_actions = [aws_sns_topic.alerts.arn]
}

# -----------------------------------------------------------------------------
# Task 4 - Monthly budget guard (hard ceiling; data lags 24-48h)
# -----------------------------------------------------------------------------

resource "aws_budgets_budget" "monthly" {
  name         = "finapi-monthly-budget"
  budget_type  = "COST"
  time_unit    = "MONTHLY"
  limit_amount = var.monthly_budget_usd
  limit_unit   = "USD"

  notification {
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    comparison_operator        = "GREATER_THAN"
    subscriber_email_addresses = [var.notification_email]
  }
}
