resource "aws_secretsmanager_secret" "backend" {
  name = "${var.project}-backend-secret"
  tags = {
    "Name" = "${var.project}-backend-secret"
  }
  # 復元期間を持たず即削除
  recovery_window_in_days = 0
}

# 初期値を入れておく(入れないと読み取り時にエラーが出てしまう為)
resource "aws_secretsmanager_secret_version" "initial" {
  secret_id     = aws_secretsmanager_secret.backend.id
  secret_string = jsonencode({})
}
