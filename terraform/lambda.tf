# =============================================================================
# 10. Always-Free Serverless Transaction Processor (AWS Lambda + CloudWatch)
# =============================================================================

data "archive_file" "transaction_processor" {
  type        = "zip"
  source_file = "${path.module}/lambda/transaction_processor.py"
  output_path = "${path.module}/lambda/transaction_processor.zip"
}

resource "aws_iam_role" "lambda_tx_role" {
  name = "${local.name_prefix}-lambda-tx-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic_logs" {
  role       = aws_iam_role.lambda_tx_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "lambda_tx_least_priv" {
  name = "${local.name_prefix}-lambda-tx-least-priv"
  role = aws_iam_role.lambda_tx_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowEncryptedAuditWriteOnly"
        Effect   = "Allow"
        Action   = ["s3:PutObject"]
        Resource = "${aws_s3_bucket.audit_logs.arn}/transactions/*"
      },
      {
        Sid    = "AllowKMSGenerateDataKey"
        Effect = "Allow"
        Action = [
          "kms:GenerateDataKey",
          "kms:Encrypt"
        ]
        Resource = aws_kms_key.GiroTakt.arn
      }
    ]
  })
}

resource "aws_cloudwatch_log_group" "lambda_tx_logs" {
  name              = "/aws/lambda/${local.name_prefix}-tx-processor"
  retention_in_days = 14
  kms_key_id        = aws_kms_key.GiroTakt.arn
}

resource "aws_lambda_function" "transaction_processor" {
  function_name = "${local.name_prefix}-tx-processor"
  description   = "GiroTakt PoC mock A2A transaction validator and encrypted S3 auditor"
  role          = aws_iam_role.lambda_tx_role.arn
  handler       = "transaction_processor.lambda_handler"
  runtime       = "python3.12"
  timeout       = 10
  memory_size   = 128

  filename         = data.archive_file.transaction_processor.output_path
  source_code_hash = data.archive_file.transaction_processor.output_base64sha256

  kms_key_arn = aws_kms_key.GiroTakt.arn

  environment {
    variables = {
      AUDIT_BUCKET = aws_s3_bucket.audit_logs.id
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.lambda_tx_logs,
    aws_iam_role_policy.lambda_tx_least_priv
  ]
}

resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "${local.name_prefix}-lambda-tx-errors"
  alarm_description   = "Alert when transaction processor Lambda records any error"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 60
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "notBreaching"

  dimensions = {
    FunctionName = aws_lambda_function.transaction_processor.function_name
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
}
