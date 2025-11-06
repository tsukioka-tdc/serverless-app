resource "aws_iam_role" "lambda" {
  count = var.role_name == null ? 1 : 0
  name  = "${var.project}-lambda-role-${var.stage}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      },
    ]
  })
}

data "aws_iam_role" "lambda" {
  name = var.role_name != null ? var.role_name : aws_iam_role.lambda[0].name
}

resource "aws_lambda_function" "this" {
  function_name = var.function_name

  role = data.aws_iam_role.lambda.arn

  package_type = var.code_config.image != null ? "Image" : "Zip"

  image_uri = var.code_config.image != null ? var.code_config.image.uri : null

  timeout     = var.code_config.timeout
  memory_size = var.code_config.memory_size

  dynamic "image_config" {
    # dynamicブロックで全部nullだとapply時に毎回change判定される為の回避
    for_each = var.code_config.image != null ? ((
      var.code_config.image.command != null ||
      var.code_config.image.entry_point != null ||
      var.code_config.image.working_directory != null
    ) ? [1] : []) : []

    content {
      command           = var.code_config.image.command
      entry_point       = var.code_config.image.entry_point
      working_directory = var.code_config.image.working_directory
    }
  }

  dynamic "vpc_config" {
    for_each = var.vpc_config != null ? [1] : []
    content {
      ipv6_allowed_for_dual_stack = var.vpc_config.ipv6_allowed_for_dual_stack
      security_group_ids          = var.vpc_config.security_group_ids
      subnet_ids                  = var.vpc_config.subnet_ids
    }
  }

  environment {
    variables = var.environment
  }

  handler = var.code_config.handler

  depends_on = [
    aws_iam_role_policy_attachment.lambda_logs,
    aws_cloudwatch_log_group.lambda
  ]

  tags = var.tags
}

resource "aws_apigatewayv2_api" "this" {
  name          = var.api_config.name
  protocol_type = "HTTP"
  tags          = var.tags
}

resource "aws_apigatewayv2_integration" "default" {
  api_id           = aws_apigatewayv2_api.this.id
  integration_type = "AWS_PROXY"

  connection_type    = "INTERNET"
  integration_method = "POST"
  integration_uri    = aws_lambda_function.this.invoke_arn
}

resource "aws_apigatewayv2_route" "default" {
  api_id    = aws_apigatewayv2_api.this.id
  route_key = "ANY ${var.api_config.path}"

  target = "integrations/${aws_apigatewayv2_integration.default.id}"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id = aws_apigatewayv2_api.this.id
  name   = "$default"

  auto_deploy = true

  dynamic "access_log_settings" {
    for_each = var.api_config.logging_enable ? [1] : []
    content {
      destination_arn = aws_cloudwatch_log_group.apigw.arn
      format = jsonencode(
        {
          "requestId" : "$context.requestId",
          "ip" : "$context.identity.sourceIp",
          "requestTime" : "$context.requestTime",
          "httpMethod" : "$context.httpMethod",
          "routeKey" : "$context.routeKey",
          "status" : "$context.status",
          "lambdaStatus" : "$context.integrationStatus",
          "protocol" : "$context.protocol",
          "responseLength" : "$context.responseLength"
        }
      )
    }

  }
}

# TODO permission (policy statement)
resource "aws_lambda_permission" "name" {
  statement_id  = "AllowExecutionAPIGW-${aws_apigatewayv2_api.this.id}"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.this.execution_arn}/*"
}

resource "aws_cloudwatch_log_group" "lambda" {
  name = "/aws/lambda/${var.function_name}"
}

resource "aws_cloudwatch_log_group" "apigw" {
  name = "/aws/apigw/${var.api_config.name}"
}

###
# role_attach_log_policy
###

data "aws_iam_policy_document" "lambda_logging" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = ["${aws_cloudwatch_log_group.lambda.arn}:*"]
  }
}

resource "aws_iam_policy" "lambda_logging" {
  count       = var.role_attach_log_policy ? 1 : 0
  name        = "${var.function_name}-lambda-logging"
  path        = "/"
  description = "IAM policy for logging from a lambda"
  policy      = data.aws_iam_policy_document.lambda_logging.json
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  count      = var.role_attach_log_policy ? 1 : 0
  role       = data.aws_iam_role.lambda.name
  policy_arn = aws_iam_policy.lambda_logging[count.index].arn
}


###
# cognito authorizer
###
resource "aws_apigatewayv2_authorizer" "this" {
  count            = var.api_config.authorizer != null ? 1 : 0
  api_id           = aws_apigatewayv2_api.this.id
  identity_sources = [for header in var.api_config.authorizer.header : "$request.header.${header}"]
  name             = var.api_config.authorizer.name

  authorizer_type = "JWT"
  jwt_configuration {
    issuer   = "https://cognito-idp.${var.api_config.authorizer.cognito.region}.amazonaws.com/${var.api_config.authorizer.cognito.userpoolId}"
    audience = var.api_config.authorizer.cognito.allowClientIdList
  }
}


###
# custom domain
###
resource "aws_apigatewayv2_domain_name" "this" {
  count = var.api_config.custom_domain != null ? 1 : 0

  domain_name = var.api_config.custom_domain.domain_name

  domain_name_configuration {
    certificate_arn = var.api_config.custom_domain.certificate_arn
    endpoint_type   = "REGIONAL"
    security_policy = "TLS_1_2"
  }
}

resource "aws_apigatewayv2_api_mapping" "this" {
  api_id = aws_apigatewayv2_api.this.id
  stage  = aws_apigatewayv2_stage.default.id

  domain_name = var.api_config.custom_domain.domain_name
}

resource "aws_route53_record" "this" {
  for_each = (try(var.api_config.custom_domain.route53_zone_id, null) != null ? toset(["A", "AAAA"]) : [])

  zone_id = var.api_config.custom_domain.route53_zone_id
  name    = aws_apigatewayv2_domain_name.this[0].domain_name
  type    = each.key

  alias {
    name                   = aws_apigatewayv2_domain_name.this[0].domain_name_configuration[0].target_domain_name
    zone_id                = aws_apigatewayv2_domain_name.this[0].domain_name_configuration[0].hosted_zone_id
    evaluate_target_health = false
  }
}

