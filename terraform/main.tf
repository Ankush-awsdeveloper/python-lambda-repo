# Resource Block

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
  source_dir = "${path.module}/../src_python_code"
  output_path = "${path.module}/../build/hello-python.zip"
}

# Create Lambda Function

resource "aws_lambda_function" "terraform_lambda_function" {
  filename      = "${path.module}/../build/hello-python.zip"
  function_name = "Terraform_based_Lambda_func"
  role          = aws_iam_role.lambda_execution_role.arn
  handler       = "hello-python.lambda_handler"
  runtime       = "python3.12"
  depends_on    = [aws_iam_role_policy_attachment.attaching_iam_policy_to_lambda_role]
  tags          = var.lambda_tag_values
}