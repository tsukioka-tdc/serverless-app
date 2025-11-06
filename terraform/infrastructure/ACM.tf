resource "aws_acm_certificate" "this" {
  domain_name = var.domain

  subject_alternative_names = ["*.${var.domain}"]
  # ACMドメイン検証方法にDNS検証を指定
  validation_method = "DNS"
}

resource "aws_route53_record" "certificate_validation" {
  for_each = {
    for dvo in aws_acm_certificate.this.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  type            = each.value.type
  ttl             = "3600"

  # レコードを追加するドメインのホストゾーンIDを指定
  zone_id = var.route53_zone_id
}
