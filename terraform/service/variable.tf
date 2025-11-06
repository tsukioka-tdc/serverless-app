variable "region" {
  type        = string
  description = "region"
}

variable "stage" {
  type        = string
  description = "stage(環境)名、今後使うものと合わせる"
}

variable "route53_zone_id" {
  type        = string
  description = "route53_zone_id"
}

variable "image_tag" {
  type        = string
  description = "デプロイするECRイメージのハッシュ"
}