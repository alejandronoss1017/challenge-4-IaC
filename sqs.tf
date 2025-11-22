# SQS Queue Module
module "sqs" {
  source  = "terraform-aws-modules/sqs/aws"
  version = "~> 5.0"

  name = "${var.project_name}-notifications-queue"

  # Long polling configuration
  receive_wait_time_seconds = 20

  # Visibility timeout for message processing
  visibility_timeout_seconds = 30

  # Message retention period (4 days)
  message_retention_seconds = 345600

  tags = {
    Name = "${var.project_name}-notifications-queue"
  }
}

# Policy to allow SNS to send messages to SQS
resource "aws_sqs_queue_policy" "sns_to_sqs" {
  queue_url = module.sqs.queue_url

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "sns.amazonaws.com"
        }
        Action = "SQS:SendMessage"
        Resource = module.sqs.queue_arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = module.sns_topic.topic_arn
          }
        }
      }
    ]
  })
}

# SNS Topic Subscription to SQS
resource "aws_sns_topic_subscription" "sns_to_sqs" {
  topic_arn = module.sns_topic.topic_arn
  protocol  = "sqs"
  endpoint  = module.sqs.queue_arn
}

