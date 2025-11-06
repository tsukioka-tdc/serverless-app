resource "aws_ecr_repository" "lambda" {
  name = "${var.project}-lambda-repository-${var.stage}"

  # ECR内にimageが残っていても削除するようにする
  force_delete = true

  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}