output "vpc_id" {
  description = "ID of the segmented GiroTakt VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs across 2 AZs"
  value       = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

output "private_app_subnet_ids" {
  description = "Private application subnet IDs across 2 AZs"
  value       = [aws_subnet.private_app_a.id, aws_subnet.private_app_b.id]
}

output "private_data_subnet_ids" {
  description = "Private data subnet IDs across 2 AZs"
  value       = [aws_subnet.private_data_a.id, aws_subnet.private_data_b.id]
}

output "kms_key_arn" {
  description = "ARN of the GiroTakt customer-managed KMS key"
  value       = aws_kms_key.GiroTakt.arn
}

output "audit_s3_bucket_name" {
  description = "Encrypted S3 bucket storing CloudTrail and transaction audit logs"
  value       = aws_s3_bucket.audit_logs.id
}

output "cloudtrail_arn" {
  description = "ARN of the multi-region CloudTrail audit trail"
  value       = aws_cloudtrail.main.arn
}

output "sns_alerts_topic_arn" {
  description = "SNS topic ARN for security and cost alerts"
  value       = aws_sns_topic.alerts.arn
}

output "lambda_function_name" {
  description = "Name of the mock A2A transaction processor Lambda function"
  value       = aws_lambda_function.transaction_processor.function_name
}

output "lambda_error_alarm_name" {
  description = "CloudWatch alarm monitoring transaction processor errors"
  value       = aws_cloudwatch_metric_alarm.lambda_errors.alarm_name
}
