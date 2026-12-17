# Resource Block

resource "aws_s3_bucket" "s3_bucket_for_lambda" {
  bucket = var.s3_lambda_bucket_name
  region = var.deployment_region
  tags   = var.s3_bucket_tag_values

}


resource "aws_s3_bucket_notification" "s3_notification" {
  bucket = aws_s3_bucket.s3_bucket_for_lambda.id
  lambda_function {
    lambda_function_arn = aws_lambda_function.terraform_lambda_function.arn
    events              = ["s3:ObjectCreated:*"]
  }
  depends_on = [aws_lambda_permission.allow_s3]

}

resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowExecutionFromS3"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.terraform_lambda_function.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.s3_bucket_for_lambda.arn
}

resource "aws_iam_role" "lambda_execution_role" {
  name               = "terraform_aws_lambda_role"
  assume_role_policy = <<EOF
  {
    "Version": "2012-10-17",
    "Statement": [
      {
        "Action": "sts:AssumeRole",
        "Principal": {
          "Service": "lambda.amazonaws.com"
        },
        "Effect": "Allow",
        "Sid": ""
      }
    ]
  }
EOF
}

resource "aws_iam_policy" "iam_policy_for_lambda_role" {
  name        = "aws_iam_policy_for_terraform_lambda_role"
  path        = "/"
  description = "Policy for Terraform Lambda role"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
        ]
        Effect   = "Allow"
        Resource = "arn:aws:logs:*:*:*"
      },
    ]
  })
}
resource "aws_iam_role_policy_attachment" "attaching_iam_policy_to_lambda_role" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = aws_iam_policy.iam_policy_for_lambda_role.arn
}


# Data archive block for creating python lambda zip package
# In Terraform "path.module" is current directory

data "archive_file" "zip_the_python_code" {
  type        = "zip"
  source_dir  = "${path.module}/../src_python_code"
  output_path = "${path.module}/../build/hello-python.zip"
}

# Create Lambda Function

resource "aws_lambda_function" "terraform_lambda_function" {
  filename      = data.archive_file.zip_the_python_code.output_path
  source_code_hash = data.archive_file.zip_the_python_code.output_base64sha256
  function_name = "Terraform_based_Lambda_func"
  role          = aws_iam_role.lambda_execution_role.arn
  handler       = "hello-python.lambda_handler"
  runtime       = "python3.12"
  depends_on    = [aws_iam_role_policy_attachment.attaching_iam_policy_to_lambda_role]
  tags          = var.lambda_tag_values
}