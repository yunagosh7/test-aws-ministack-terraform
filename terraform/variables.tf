variable "aws_region" {
  type    = string
  default = "us-west-1"
}

variable "api_secret_key" {
  type        = string
  description = "Secret key para la API"
  sensitive   = true
}

variable "aws_access_key" {
  type = string
  description = "Access key for AWS"
  sensitive = true
}

variable "aws_secret_key" {
  type = string
  description = "Secret key for AWS"
  sensitive = true
}

variable "api_image_tag" {
  type    = string
  default = "0.0.1"
}

variable "aws_endpoint" {
  type = string
  default = "http://localhost:4566"
}