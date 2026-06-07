output "cluster_endpoint" { value = aws_eks_cluster.main.endpoint }
output "cluster_name" { value = aws_eks_cluster.main.name }
output "region" { value = var.aws_region }
output "vpc_id" { value = aws_vpc.main.id }
output "assets_bucket_name" { value = aws_s3_bucket.assets.id }

# Grader Credentials
output "grader_username" { value = aws_iam_user.dev_view.name }
output "grader_password" {
  value     = aws_iam_user_login_profile.dev_view_login.password
  sensitive = true
}
output "grader_access_key" {
  value     = aws_iam_access_key.dev_view_keys.id
  sensitive = true
}
output "grader_secret_key" {
  value     = aws_iam_access_key.dev_view_keys.secret
  sensitive = true
}