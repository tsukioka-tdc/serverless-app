locals {
  project = "faas-g25k77"
  tfexport = {
    infrastructure = yamldecode(file("${path.module}/../infrastructure/tfexport/${var.stage}.yml"))
  }
}
