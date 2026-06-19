# Outputs surfaced after the observability module is wired in
output "log_group_name" {
  description = "Name of the CloudWatch log group"
  value       = module.observability.log_group_name
}

output "sns_topic_arn" {
  description = "ARN of the SNS alerts topic"
  value       = module.observability.sns_topic_arn
}

output "alarm_names" {
  description = "Names of the CloudWatch alarms created"
  value       = module.observability.alarm_names
}

output "budget_name" {
  description = "Name of the monthly budget guard"
  value       = module.observability.budget_name
}
