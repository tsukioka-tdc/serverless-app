locals {
  # プロジェクト名の定義と制約
  # 制約ルール:
  # - 3-30文字の長さ
  # - 小文字、数字、ハイフンのみ許可
  # - ハイフンで開始・終了しない
  # - 連続するハイフンは禁止
  project = "faas-basic-web-api-test"
}

resource "terraform_data" "project_name_validation" {
  lifecycle {
    precondition {
      condition = (length(local.project) >= 3 && length(local.project) <= 30 &&
        can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", local.project)) &&
      !can(regex("--", local.project)))
      error_message = "プロジェクト名は小文字、数字、ハイフンのみを使用し、3-30文字でなければなりません。ハイフンで開始・終了してはいけません。連続するハイフンは禁止です。"
    }
  }
}
