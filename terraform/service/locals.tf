locals {
  project = "faas-basic-web-api-test"
  tfexport = {
    infrastructure = yamldecode(file("${path.module}/../infrastructure/tfexport/${var.stage}.yml"))
  }
}