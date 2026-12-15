# Varaible file

variable "lambda_tag_values" {
  type = map(string)
  default = {
    "Environment"     = "Dev"
    "ApplicationName" = "DemoApplication"
  }

}