# sns topic and subscription
resource "aws_sns_topic" "alerts" {
  name = "tf-ec2-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.email_subscription
}

# EC2 instance (the one Lambda will reboot)
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64*"]
  }
}

resource "aws_instance" "target" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type

  tags = {
    Name = "tf-test-instance"
  }
}

# package the lambda code
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/../lambda_function/lambda_function.py"
  output_path = "${path.module}/lambda_function.zip"
}

# --- lambda function ---
resource "aws_lambda_function" "remediation" {
  function_name = "tf-ec2-remediation"
  role          = aws_iam_role.lambda_exec.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.11"

  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  timeout = 15

  environment {
    variables = {
      INSTANCE_ID   = aws_instance.target.id
      SNS_TOPIC_ARN = aws_sns_topic.alerts.arn
      DRY_RUN       = tostring(var.dry_run)
    }
  }
}

# function URL (this is what Sumo webhook calls)
resource "aws_lambda_function_url" "remediation_url" {
  function_name      = aws_lambda_function.remediation.function_name
  authorization_type = "NONE"
}

# public invoke permission for Function URL
# note: AWS has been evolving Function URL permissions; this covers the common case.
resource "aws_lambda_permission" "allow_public_function_url" {
  statement_id           = "AllowPublicInvokeFunctionUrl"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.remediation.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}
