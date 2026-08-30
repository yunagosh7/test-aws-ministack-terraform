resource "aws_s3_bucket" "app_bucket" {
  bucket = "app-bucket-${var.aws_region}"
}

resource "aws_sqs_queue" "s3_worker_queue" {
  name = "s3-worker-queue"
}

resource "aws_sqs_queue" "dynamo_worker_queue" {
  name = "dynamo-worker-queue"
}

resource "aws_sns_topic" "orders_topic" {
  name = "orders-topic"
}

resource "aws_dynamodb_table" "orders_table" {
  name         = "OrdersTable"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "OrderId"

  attribute {
    name = "OrderId"
    type = "S"
  }
}

resource "aws_ecr_repository" "api_repository" {
  name = "api_repository"
}

resource "docker_image" "api_image" {
  # name = "${aws_ecr_repository.api_repository.repository_url}:${var.api_image_tag}"
  name = "localhost:4566/${aws_ecr_repository.api_repository.name}:${var.api_image_tag}"

  build {
    context = "../api"
    dockerfile = "Dockerfile"
  }
}

resource "docker_registry_image" "api_push" {
  name = docker_image.api_image.name
}

resource "local_file" "api_env" {
  filename = "${path.module}/../api/.env"
  content  = <<EOT
API_PORT=3000
APP_REGION=us-west-1
AWS_ENDPOINT_URL=http://ministack:4566
TOPIC_ARN=${aws_sns_topic.orders_topic.arn}
EOT
}