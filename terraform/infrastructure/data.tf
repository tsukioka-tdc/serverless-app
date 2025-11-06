data "aws_s3_bucket" "remote_state" {
  count = var.remote_state_bucket_name == null ? 0 : 1
  bucket = var.remote_state_bucket_name
}