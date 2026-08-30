output "s3_bucket_name" {
  value = aws_s3_bucket.app_bucket.bucket
}

output "orders_topic_arn" {
  value = aws_sns_topic.orders_topic.arn
}

output "s3_worker_queue_url" {
  value = aws_sqs_queue.s3_worker_queue.id
}