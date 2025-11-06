#!/bin/bash
#
# devcontainer内でのセットアップが完了しているか確認します。

####################################### Const values #######################################
CREDENTIALS="$HOME/.aws/credentials"
CONFIG="$HOME/.aws/config"
HANDSON_ACCOUNT_ID=059475411388
HANDSON_REGION=ap-northeast-1
SRC_PROFILE=tdc
EXPORT_PROFILE=handson
WORK_DIR="/workspace"
ID_PATTERN='faas-[a-z|0-9]{6,9}'
SERVERLESS_YML="$WORK_DIR/serverless.yml"
SERVERLESS_VAR_DIR="$WORK_DIR/config"
GITLAB_CI_YML="$WORK_DIR/.gitlab-ci.yml"
TF_INFRA_LOCALS="$WORK_DIR/terraform/infrastructure/locals.tf"
TF_INFRA_VARIABLES="$WORK_DIR/terraform/infrastructure/tfvars/dev.tfvars"
TF_SERVICE_LOCALS="$WORK_DIR/terraform/service/locals.tf"
TF_SERVICE_VARIABLES="$WORK_DIR/terraform/service/tfvars/dev.tfvars"
GITHUB_ACIONS_CHECK_YML="$WORK_DIR/.github/workflows/1_check.yml"
GITHUB_ACIONS_DEV_DEPLOY_YML="$WORK_DIR/.github/workflows/2_dev_deploy.yml"
GITHUB_ACIONS_REV_DEPLOY_YML="$WORK_DIR/.github/workflows/2_review_deploy.yml"
GITHUB_ACIONS_DEV_REMOVE_YML="$WORK_DIR/.github/workflows/3_dev_remove.yml"
GITHUB_ACIONS_REV_REMOVE_YML="$WORK_DIR/.github/workflows/3_review_remove.yml"
GITHUB_OIDC_ROLE_ARN_PATTERN="arn:aws:iam::$HANDSON_ACCOUNT_ID:role/$ID_PATTERN-github-oidc"
APPS_DOMAIN_PATTERN="^$ID_PATTERN\.faas-handson\.cnt-tdc\.com$"
AWS_ROUTE53_ZONE_ID='Z081696930L1LECB0BFZF'
ECR_REPOSITORY_NAME_PATTERN="^$ID_PATTERN-lambda-repository-dev$"

####################################### Function definitions #######################################

#######################################
# 標準エラー出力にメッセージを出力します。
# Arguments:
#   出力するメッセージ
# Outputs:
#   標準エラー出力にメッセージを出力する
#######################################
err() {
  echo "[$(date +'%Y-%m-%dT%H:%M:%S%z')]: $*" >&2
}

#######################################
# awsの認証情報を確認します。
# Globals:
#   CREDENTIALS: aws認証情報ファイルパス
# Arguments:
#   確認するプロファイル名
# Returns:
#   確認失敗の場合エラーコード（1）
#######################################
function valid_a_credential () {
  if ! grep -q "^\[$1\]" $CREDENTIALS; then
    err "[$1]の認証情報が未設定です。"
    return 1
  fi

  cred_params=$(awk -vRS= "/\\[$1\\]/,/\\[/{print}" "$CREDENTIALS")

  if ! `echo $cred_params | grep -qE "aws_access_key_id\s*="`; then
    err "[$1]のaws_access_key_idが未設定です。"
    return 1
  fi

  if ! `echo $cred_params | grep -qE "aws_secret_access_key\s*="`; then
    err "[$1]のaws_secret_access_keyが未設定です。"
    return 1
  fi
}

#######################################
# awsプロファイルを確認します。
# Globals:
#   CONFIG: awsプロファイル設定ファイルパス
#   HANDSON_REGION: ハンズオンで使用するAWSリージョン
#   HANDSON_ACCOUNT_ID: ハンズオンで使用するAWSアカウントID
#   SRC_PROFILE: ハンズオンで使用するソースプロファイル名
#   EXPORT_PROFILE: AWS_PROFILEに設定するプロファイル名
# Arguments:
#   確認するプロファイル名
# Returns:
#   確認失敗の場合エラーコード（1）
#######################################
function valid_a_profile () {
  section="profile $1"
  if ! grep -q "^\[$section\]" "$CONFIG"; then
    err "プロファイル[$1]が未設定です。"
    return 1
  fi

  conf_params=$(awk -vRS= "/\\[$section\\]/,/\\[/{print}" "$CONFIG")

  if ! `echo $conf_params | grep -qE "region\s*=\s*$HANDSON_REGION"`; then
    err "プロファイル[$1]のregionが未設定です。"
    return 1
  fi

  if ! `echo $conf_params | grep -qE "role_arn\s*=\s*arn:aws:iam::$HANDSON_ACCOUNT_ID:role/hono-faas-basic-webapi-handson"`; then
    err "プロファイル[$1]のrole_arnが未設定です。"
    return 1
  fi

  if ! `echo $conf_params | grep -qE "source_profile\s*=\s*$SRC_PROFILE"`; then
    err "プロファイル[$1]のsource_profileが未設定です。"
    return 1
  fi

  if ! `echo $conf_params | grep -qE "cli_pager\s*=\s*"`; then
    err "プロファイル[$1]のcli_pagerが未設定です。"
    return 1
  fi

  # 環境変数チェック
  if [ -z "${AWS_PROFILE}" ]; then
    err "環境変数にAWS_PROFILEが設定されていません。"
    return 1
  fi

  # プロファイル名誤りチェック
  if [ "${AWS_PROFILE}" != "$EXPORT_PROFILE" ]; then
    err "環境変数AWS_PROFILEが「$1」に設定されていません。"
    return 1
  fi
}

#######################################
# yamlプロパティエラー時のメッセージを出力します。
# Arguments:
#   プロパティ名
# Outputs:
#   標準エラー出力へyamlプロパティエラーメッセージを出力する
#######################################
function yaml_prop_err() {
  err "プロパティ: 「$1」 が修正されていません"
}

#######################################
# Serverlessフレームワークの設定内容を確認します。
# Arguments:
#   設定ファイルパス
# Returns:
#   確認失敗の場合エラーコード（1）
#######################################
function valid_a_serverless_config() {
  # Target properties
  key_service="service"
  key_domain_name="custom.customDomain.domainName"
  key_crt_name="custom.customDomain.certificateName"

  service=`yq '.'$key_service $1`
  if ! [[ $service =~ ^faas-[a-z][0-9]+$ ]]; then
    yaml_prop_err $key_service
    return 1
  fi

  domain_name=`yq '.'$key_domain_name $1`
  if ! [[ $domain_name =~ \
    ^\$\{sls:stage\}-api-[a-z][0-9]+\.faas-handson\.cnt-tdc\.com$ ]]; then
      yaml_prop_err $key_domain_name
      return 1
  fi

  crt_name=`yq '.'$key_crt_name $1`
  if ! [[ $crt_name =~ ^\*\.faas-handson\.cnt-tdc\.com$ ]]; then
    yaml_prop_err $key_crt_name
    return 1
  fi
}

#######################################
# Serverlessフレームワークの変数の設定内容を確認します。
# Arguments:
#   変数設定ファイルパス
# Returns:
#   確認失敗の場合エラーコード（1）
#######################################
valid_serverless_variables() {
  # Target properties
  key_short_prefix="shortPrefix"

  short_prefix=`yq '.'$key_short_prefix $1`
  if ! [[ $short_prefix =~ ^faas-[a-z][0-9]+$ ]]; then
    yaml_prop_err $key_short_prefix
    return 1
  fi
}

#######################################
# GitLab CI設定ファイルの内容を確認します。
# Globals:
#   HANDSON_ACCOUNT_ID: デプロイ先のAWSアカウントID
# Arguments:
#   変数設定ファイルパス
# Returns:
#   確認失敗の場合エラーコード（1）
#######################################
valid_gitlab_ci_settings() {
  # Target properties
  key_apps_domain="variables.APPS_DOMAIN"
  key_aws_account="variables.AWS_ACCOUNT"
  key_img_path="variables.IMAGE_PATH"

  apps_domain=`yq '.'$key_apps_domain $1`
  if ! [[ $apps_domain =~ ^-api-[a-z][0-9]+\.faas-handson\.cnt-tdc\.com$ ]]; then
    yaml_prop_err $key_apps_domain
    return 1
  fi

  aws_account=`yq '.'$key_aws_account $1`
  if ! [[ $aws_account == $HANDSON_ACCOUNT_ID ]]; then
    yaml_prop_err $key_aws_account
    return 1
  fi

  img_path=`yq '.'$key_img_path $1`
  if ! [[ $img_path =~ ^faas-[a-z][0-9]+-lambda-repository-dev$ ]]; then
    yaml_prop_err $key_img_path
    return 1
  fi
}

#######################################
# GitHub Actions の `check` Workflowファイルの内容を確認します。
# Deprecated: checkワークフローからビルドジョブを削除したため、この関数は現在使用されていません。
# Globals:
#   GITHUB_OIDC_ROLE_ARN_PATTERN: GitHub OIDC用IAMロールARNの正規表現パターン
#   HANDSON_REGION: ハンズオンで使用するAWSリージョン
#   ECR_REPOSITORY_NAME_PATTERN: ECRリポジトリ名の正規表現パターン
# Arguments:
#   変数設定ファイルパス
# Returns:
#   確認失敗の場合エラーコード（1）
#######################################
valid_github_actions_check_workflow() {
  # Target properties
  key_repository="jobs.build.with.repository"
  key_assume_role="jobs.build.with.assume_role"
  key_aws_region="jobs.build.with.aws_region"

  repository=`yq '.'$key_repository $1`
  if ! [[ $repository =~ $ECR_REPOSITORY_NAME_PATTERN ]]; then
    yaml_prop_err $key_repository
    return 1
  fi

  assume_role=`yq '.'$key_assume_role $1`
  if ! [[ $assume_role =~ $GITHUB_OIDC_ROLE_ARN_PATTERN ]]; then
    yaml_prop_err $key_assume_role
    return 1
  fi

  aws_region=`yq '.'$key_aws_region $1`
  if ! [[ $aws_region == $HANDSON_REGION ]]; then
    yaml_prop_err $key_aws_region
    return 1
  fi
}

#######################################
# GitHub Actions の `deploy` Workflowファイルの内容を確認します。
# Globals:
#   GITHUB_OIDC_ROLE_ARN_PATTERN: GitHub OIDC用IAMロールARNの正規表現パターン
#   HANDSON_REGION: ハンズオンで使用するAWSリージョン
# Arguments:
#   変数設定ファイルパス
# Returns:
#   確認失敗の場合エラーコード（1）
#######################################
valid_github_actions_deploy_workflow() {
  # Target properties
  key_repository="jobs.deploy.with.repository"
  key_assume_role="jobs.deploy.with.assume_role"
  key_aws_region="jobs.deploy.with.aws_region"

  repository=`yq '.'$key_repository $1`
  if ! [[ $repository =~ $ECR_REPOSITORY_NAME_PATTERN ]]; then
    yaml_prop_err $key_repository
    return 1
  fi

  assume_role=`yq '.'$key_assume_role $1`
  if ! [[ $assume_role =~ $GITHUB_OIDC_ROLE_ARN_PATTERN ]]; then
    yaml_prop_err $key_assume_role
    return 1
  fi

  aws_region=`yq '.'$key_aws_region $1`
  if ! [[ $aws_region == $HANDSON_REGION ]]; then
    yaml_prop_err $key_aws_region
    return 1
  fi
}

#######################################
# GitHub Actions の `remove` Workflowファイルの内容を確認します。
# Globals:
#   GITHUB_OIDC_ROLE_ARN_PATTERN: GitHub OIDC用IAMロールARNの正規表現パターン
#   HANDSON_REGION: ハンズオンで使用するAWSリージョン
# Arguments:
#   変数設定ファイルパス
# Returns:
#   確認失敗の場合エラーコード（1）
#######################################
valid_github_actions_remove_workflow() {
  # Target properties
  key_assume_role="jobs.remove.with.assume_role"
  key_aws_region="jobs.remove.with.aws_region"

  assume_role=`yq '.'$key_assume_role $1`
  if ! [[ $assume_role =~ $GITHUB_OIDC_ROLE_ARN_PATTERN ]]; then
    yaml_prop_err $key_assume_role
    return 1
  fi

  aws_region=`yq '.'$key_aws_region $1`
  if ! [[ $aws_region == $HANDSON_REGION ]]; then
    yaml_prop_err $key_aws_region
    return 1
  fi
}

#######################################
# Terraformの設定値エラー時のメッセージを出力します。
# Arguments:
#   プロパティ名
# Outputs:
#   標準エラー出力へTerraformの設定値エラーメッセージを出力する
#######################################
function tf_variables_err() {
  err "変数: 「$1」 が修正されていません"
}

#######################################
# infrastructure の locals.tfの内容を確認します。
# Globals:
#   ID_PATTERN: 社員番号の正規表現パターン
# Arguments:
#   変数設定ファイルパス
# Returns:
#   確認失敗の場合エラーコード（1）
#######################################
valid_tf_infra_locals() {
  project=`grep project $1 | sed -e 's/project\s*=\s*//' -e 's/"//g'`
  if ! [[ $project =~ $ID_PATTERN ]]; then
    tf_variables_err project
    return 1
  fi
}

#######################################
# service の locals.tfの内容を確認します。
# Globals:
#   ID_PATTERN: 社員番号の正規表現パターン
# Arguments:
#   変数設定ファイルパス
# Returns:
#   確認失敗の場合エラーコード（1）
#######################################
valid_tf_service_locals() {
  project=`grep project $1 | sed -e 's/project\s*=\s*//' -e 's/"//g'`
  if ! [[ $project =~ $ID_PATTERN ]]; then
    tf_variables_err project
    return 1
  fi
}

#######################################
# infrastructure の tfvarの内容を確認します。
# Globals:
#   APP_DOMAIN_PATTERN: アプリケーションドメインの正規表現パターン
#   AWS_ROUTE53_ZONE_ID: Route53のゾーンID
# Arguments:
#   変数設定ファイルパス
# Returns:
#   確認失敗の場合エラーコード（1）
#######################################
valid_tf_infra_vars() {
  domain=`grep domain $1 | sed -e 's/domain\s*=\s*//' -e 's/"//g'`
  if ! [[ $domain =~ $APP_DOMAIN_PATTERN ]]; then
    tf_variables_err domain
    return 1
  fi

  zone_id=`grep route53_zone_id $1 | sed -e 's/route53_zone_id\s*=\s*//' -e 's/"//g'`
  if ! [[ $zone_id = $AWS_ROUTE53_ZONE_ID ]]; then
    tf_variables_err route53_zone_id
    return 1
  fi

  # アンコメントされているかだけ確認する
  if ! grep -E '^\s*github_owner\s*=' $1 > /dev/null; then
    tf_variables_err github_owner
    return 1
  fi

  # アンコメントされているかだけ確認する
  if ! grep -E '^\s*github_repo\s*=' $1 > /dev/null; then
    tf_variables_err github_repo
    return 1
  fi
}

#######################################
# service の tfvarの内容を確認します。
# Globals:
#   AWS_ROUTE53_ZONE_ID: Route53のゾーンID
# Arguments:
#   変数設定ファイルパス
# Returns:
#   確認失敗の場合エラーコード（1）
#######################################
valid_tf_service_vars() {
  zone_id=`grep route53_zone_id $1 | sed -e 's/route53_zone_id\s*=\s*//' -e 's/"//g'`
  if ! [[ $zone_id = $AWS_ROUTE53_ZONE_ID ]]; then
    tf_variables_err route53_zone_id
    return 1
  fi
}

####################################### main #######################################

# ハンズオン用の認証情報が設定されているか確認
if ! valid_a_profile handson-raw; then
  err "handsonプロファイルが設定されていません。"
  exit 1
fi

# 認証情報が正しいか確認
if ! aws sts get-caller-identity --region $HANDSON_REGION; then
  err "AWS認証情報に誤りがあります。"
  exit 1
fi

if ! valid_tf_infra_locals $TF_INFRA_LOCALS; then
  err "${TF_INFRA_LOCALS}の修正が完了していません。"
  exit 1
fi

if ! valid_tf_infra_vars $TF_INFRA_VARIABLES; then
  err "${TF_INFRA_VARIABLES}の修正が完了していません。"
  exit 1
fi

if ! valid_tf_service_locals $TF_SERVICE_LOCALS; then
  err "${TF_SERVICE_LOCALS}の修正が完了していません。"
  exit 1
fi

if ! valid_tf_service_vars $TF_SERVICE_VARIABLES; then
  err "${TF_SERVICE_VARIABLES}の修正が完了していません。"
  exit 1
fi

if ! valid_github_actions_deploy_workflow $GITHUB_ACIONS_DEV_DEPLOY_YML; then
  err "${GITHUB_ACIONS_DEV_DEPLOY_YML}の修正が完了していません。"
  exit 1
fi

if ! valid_github_actions_deploy_workflow $GITHUB_ACIONS_REV_DEPLOY_YML; then
  err "${GITHUB_ACIONS_REV_DEPLOY_YML}の修正が完了していません。"
  exit 1
fi

if ! valid_github_actions_remove_workflow $GITHUB_ACIONS_DEV_REMOVE_YML; then
  err "${GITHUB_ACIONS_DEV_REMOVE_YML}の修正が完了していません。"
  exit 1
fi

if ! valid_github_actions_remove_workflow $GITHUB_ACIONS_REV_REMOVE_YML; then
  err "${GITHUB_ACIONS_REV_REMOVE_YML}の修正が完了していません。"
  exit 1
fi

echo '"AWS CLIの設定" 及び "サービス名の設定"が完了しています！'
