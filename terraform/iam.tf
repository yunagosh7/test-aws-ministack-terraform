resource "aws_iam_role" "api_role" {
  name = "api-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "api_permissions_policy" {
  name = "api-permissions-policy"
  role = aws_iam_role.api_role.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Action = [
        "sns:Publish"
      ]

      Resource = aws_sns_topic.orders_topic.arn
    }]
  })
}

resource "aws_iam_role" "dynamo_worker_role" {
  name = "dynamo-worker-role"

  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}


resource "aws_iam_role_policy" "dynamo_worker_permissions_policy" {
    name = "dynamo-worker-permissions-policy"
    role = aws_iam_role.dynamo_worker_role.id

    policy = jsonencode({
      Version = "2012-10-17"

      Statement = [
        {
        Effect = "Allow"

        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes",
        ]

        Resource = [
          aws_sqs_queue.dynamo_worker_queue.arn,
        ]
      },
      {
        Effect = "Allow"

        Action = [
          "dynamodb:PutItem"
        ]

        Resource = [
          aws_dynamodb_table.orders_table.arn
        ]
      }
      ]
    })
}


resource "aws_iam_role" "s3_worker_role" {
  name = "s3-worker-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "s3_worker_permissions_policy" {
  name = "s3-worker-permissions-policy"

  role = aws_iam_role.s3_worker_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"

        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]

        Resource = aws_sqs_queue.s3_worker_queue.arn
      },
      {
        Effect = "Allow"

        Action = [
          "s3:PutObject"
        ]

        Resource = "${aws_s3_bucket.app_bucket.arn}/*"
      }
    ]
  })
}


data "aws_iam_policy_document" "s3_queue_policy_data" {
  statement {
    sid = "AllowSNSPublish"
    effect = "Allow"

    principals {
      type = "Service"
      identifiers = ["sns.amazonaws.com"]
    }

    actions = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.s3_worker_queue.arn]

    condition {
      test = "ArnEquals"
      variable = "aws:SourceArn"
      values = [aws_sns_topic.orders_topic.arn]
    }
  }
}

resource "aws_sqs_queue_policy" "s3_queue_policy" {
  queue_url = aws_sqs_queue.s3_worker_queue.id
  policy = data.aws_iam_policy_document.s3_queue_policy_data.json
}

data "aws_iam_policy_document" "dynamo_queue_policy_data" {
  statement {
    sid = "AllowSNSPublish"
    effect = "Allow"

    principals {
      type = "Service"
      identifiers = ["sns.amazonaws.com"]
    }

    actions = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.dynamo_worker_queue.arn]

    condition {
      test = "ArnEquals"
      variable = "aws:SourceArn"
      values = [aws_sns_topic.orders_topic.arn]
    }
  }
}

resource "aws_sqs_queue_policy" "dynamo_queue_policy" {
  queue_url = aws_sqs_queue.dynamo_worker_queue.id
  policy = data.aws_iam_policy_document.dynamo_queue_policy_data.json
}