# Varaible file

variable "lambda_tag_values" {
  type = map(string)
  default = {
    "Environment"     = "Dev"
    "ApplicationName" = "DemoApplication"
  }

}

variable "s3_bucket_tag_values" {
  type = map(string)
  default = {
    "Environment"     = "Dev"
    "ApplicationName" = "DemoApplication"
  }

}

variable "s3_lambda_bucket_name" {
  type    = string
  default = "s3-bucket-for-lambda-17dec2026"
}

variable "deployment_region" {
  type    = string
  default = "us-east-1"
}