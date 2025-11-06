data "aws_ecr_image" "this" {
  repository_name = split("/", local.tfexport.infrastructure.aws.ecr.lambda.repository_url)[1]
  image_tag       = var.image_tag
}

module "service" {
  source                 = "../modules/service"
  project                = local.project
  region                 = var.region
  stage                  = var.stage
  function_name          = "${local.project}-api-${var.stage}"
  role_attach_log_policy = true
  api_config = {
    name           = "${local.project}-api"
    path           = "/{any+}"
    logging_enable = true
    custom_domain = {
      domain_name     = "${var.stage}.${local.tfexport.infrastructure.aws.acm.domain}"
      certificate_arn = local.tfexport.infrastructure.aws.acm.arn
      route53_zone_id = var.route53_zone_id
    }
  }

  code_config = {
    image = {
      uri = data.aws_ecr_image.this.image_uri
    }
  }
}
