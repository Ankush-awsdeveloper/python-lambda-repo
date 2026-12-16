# Output block file


output "terraform_aws_role_output" {
  value = aws_iam_role.lambda_execution_role.name
}

output "terraform_aws_role_arn_output" {
  value = aws_iam_policy.iam_policy_for_lambda_role.arn
}

output "terraform_logging_arn_output" {
  value = aws_iam_policy.iam_policy_for_lambda_role.arn
}