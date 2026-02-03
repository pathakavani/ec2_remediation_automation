# Trust policy so Lambda service can assume the role
resource "aws_iam_role" "lambda_exec" {
  name = "tf-lambda-exec-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = { Service = "lambda.amazonaws.com" },
      Action = "sts:AssumeRole"
    }]
  })
}

# basic logging to CloudWatch
resource "aws_iam_role_policy_attachment" "basic_execution" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# earlier, we gave AmazonEC2FullAccess and AmazonSNSFullAccess permissions to lambda, but-
# least-privilege inline policy: reboot ONLY our instance + publish ONLY to our topic
resource "aws_iam_role_policy" "lambda_inline" {
  name = "tf-lambda-inline-policy"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid    = "RebootOnlyTargetInstance",
        Effect = "Allow",
        Action = ["ec2:RebootInstances"],
        Resource = "*",
        Condition = {
          StringEquals = {
            "ec2:ResourceTag/Name" = aws_instance.target.tags["Name"]
          }
        }
      },
      {
        Sid      = "PublishToAlertsTopic",
        Effect   = "Allow",
        Action   = ["sns:Publish"],
        Resource = aws_sns_topic.alerts.arn
      }
    ]
  })
}
