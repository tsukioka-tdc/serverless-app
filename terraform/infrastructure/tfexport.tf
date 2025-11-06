data "aws_caller_identity" "current" {}

locals {
  export_contents = {
    aws = {
      account = data.aws_caller_identity.current.account_id
      region  = var.region
      ecr = {
        lambda = {
          repository_url = module.infra.ecr_repository_url
          arn            = module.infra.ecr_repository_arn
        }
      }
      acm = {
        domain = var.domain
        arn    = aws_acm_certificate.this.arn
      }
      iam = {
        role = {
          github_oidc = {
            arn = aws_iam_role.github_oidc.arn
          }
        }
      }
    }
  }
}


resource "local_file" "tfexports" {
  filename = "${path.module}/tfexport/${var.stage}.yml"
  content  = yamlencode(local.export_contents)
}