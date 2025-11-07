region          = "ap-northeast-1"
stage           = "dev"
domain          = "faas-g25k77.faas-handson.cnt-tdc.com"
route53_zone_id = "Z081696930L1LECB0BFZF"

# GitHub Actions 用の設定（必要になったらコメントアウトを解除して使用してください）
github_owner                = "tsukioka-tdc"
github_repo                 = "serverless-app"
remote_state_bucket_name    = "faas-g25k77-remote-state"
