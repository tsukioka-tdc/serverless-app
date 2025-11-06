resource "aws_iam_role" "github_oidc" {
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([{
      Effect = "Allow"
      Principal = {
        Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringLike = {
          "token.actions.githubusercontent.com:sub" = [
            "repo:${var.github_owner}/${var.github_repo}:*"
          ]
        }
      }
      }],
      var.enable_github_actions_debug ? [{
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/OrganizationAccountAccessRole"
        },
        Action = [
          "sts:AssumeRole"
        ]
    }] : [])
  })
  name = "${local.project}-github-oidc"
}

resource "aws_iam_policy" "edit_handson_resource" {
  name        = "${local.project}-create-handson-resource-policy"
  description = "Policy to allow creating handson reources."
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "lambda:CreateFunction",
          "lambda:UpdateFunctionCode",
          "lambda:UpdateFunctionConfiguration",
          "lambda:DeleteFunction",
          "lambda:GetFunction",
          "lambda:ListFunctions",
          "lambda:TagResource",
          "lambda:ListVersionsByFunction",
          "lambda:AddPermission",
          "lambda:RemovePermission",
          "lambda:GetPolicy",
        ]
        Resource = "arn:aws:lambda:${var.region}:${data.aws_caller_identity.current.account_id}:function:${local.project}-api-${var.stage}"
      },
      {
        Effect = "Allow"
        Action = [
          "route53:ChangeResourceRecordSets",
          "route53:GetChange",
          "route53:ListResourceRecordSets",
          "route53:GetHostedZone"
        ]
        Resource = [
          "arn:aws:route53:::hostedzone/${var.route53_zone_id}",
          "arn:aws:route53:::change/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "apigateway:POST",
          "apigateway:PUT",
          "apigateway:PATCH",
          "apigateway:DELETE",
          "apigateway:GET",
          "apigateway:TagResource"
        ]
        Resource = [
          "arn:aws:apigateway:${var.region}::/apis",
          "arn:aws:apigateway:${var.region}::/apis/*",
          "arn:aws:apigateway:${var.region}::/domainnames",
          "arn:aws:apigateway:${var.region}::/domainnames/*",
          "arn:aws:apigateway:${var.region}::/authorizers",
          "arn:aws:apigateway:${var.region}::/authorizers/*",
          "arn:aws:apigateway:${var.region}::/tags",
          "arn:aws:apigateway:${var.region}::/tags/*",
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "iam:CreateRole",
          "iam:DeleteRole",
          "iam:GetRole",
          "iam:ListRoles",
          "iam:TagRole",
          "iam:ListRolePolicies",
          "iam:AttachRolePolicy",
          "iam:DetachRolePolicy",
          "iam:CreatePolicy",
          "iam:DeletePolicy",
          "iam:GetPolicy",
          "iam:GetPolicyVersion",
          "iam:ListPolicies",
          "iam:ListPolicyVersions",
          "iam:ListAttachedRolePolicies",
          "iam:ListInstanceProfilesForRole",
          "iam:TagPolicy",
          "iam:PassRole"
        ]
        Resource = [
          "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${local.project}-*",
          "arn:aws:iam::${data.aws_caller_identity.current.account_id}:policy/${local.project}-*",
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:CompleteLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:InitiateLayerUpload",
          "ecr:BatchCheckLayerAvailability",
          "ecr:PutImage",
          "ecr:BatchGetImage",
          "ecr:DescribeImages",
          "ecr:DescribeRepositories",
          "ecr:SetRepositoryPolicy",
          "ecr:GetRepositoryPolicy"
        ]
        Resource = module.infra.ecr_repository_arn
      },
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricAlarm",
          "cloudwatch:DescribeAlarms",
          "cloudwatch:DeleteAlarms",
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:DeleteLogGroup",
          "logs:DeleteLogStream",
          "logs:TagResource",
          "logs:DescribeLogGroups",
          "logs:ListTagsForResource",
        ]
        Resource = [
          "arn:aws:logs:${var.region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${local.project}*",
          "arn:aws:logs:${var.region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/apigw/${local.project}*",
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:DescribeLogGroups",
          "logs:CreateLogDelivery",
          "logs:DescribeResourcePolicies",
          "logs:DeleteLogDelivery",
          "logs:ListLogDeliveries",
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "edit_handson_resource" {
  role       = aws_iam_role.github_oidc.name
  policy_arn = aws_iam_policy.edit_handson_resource.arn
}

resource "aws_iam_policy" "remote_state_access" {
  count = var.remote_state_bucket_name == null ? 0 : 1
  name        = "${local.project}-remote-state-access-policy"
  description = "Policy to allow creating handson reources."
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:GetObject",
          "s3:GetObjectAcl",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          "${data.aws_s3_bucket.remote_state[count.index].arn}/*",
          data.aws_s3_bucket.remote_state[count.index].arn
        ]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "remote_state_access" {
  count = var.remote_state_bucket_name == null ? 0 : 1
  role       = aws_iam_role.github_oidc.name
  policy_arn = aws_iam_policy.remote_state_access[count.index].arn
}