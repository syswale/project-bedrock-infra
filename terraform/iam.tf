# Creating the Developer IAM User
resource "aws_iam_user" "dev_view" {
  name          = "bedrock-dev-view"
  force_destroy = true
}

# Generate Console Password and Access Keys
resource "aws_iam_user_login_profile" "dev_view_login" {
  user                    = aws_iam_user.dev_view.name
  password_reset_required = false 
}

resource "aws_iam_access_key" "dev_view_keys" {
  user = aws_iam_user.dev_view.name
}

# Attach AWS Managed ReadOnlyAccess
resource "aws_iam_user_policy_attachment" "dev_view_readonly" {
  user       = aws_iam_user.dev_view.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# Attach S3 PutObject Permission for the specific bucket
resource "aws_iam_user_policy" "dev_view_s3_put" {
  name = "bedrock-s3-upload-policy"
  user = aws_iam_user.dev_view.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "s3:PutObject"
      Resource = "${aws_s3_bucket.assets.arn}/*"
    }]
  })
}