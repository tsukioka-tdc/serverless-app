module "infra" {
  source  = "../modules/infrastructure"
  stage   = var.stage
  project = local.project
  region  = var.region
}