# サーバーレスアプリケーション基礎研修(構築ハンズオン編)

- 完了目安: 2時間
- 不明な点がある場合はこのissueに `@falcon`(運営チーム)をメンションして質問してください。

## 事前準備

1. issueの作成

- [x] 当ページの下記にある`作成 イシュー`ボタンをクリックする。
- [x] このイシューの担当者に自分を割り当てる。
- [ ] イシューが作成されたら、こちらのチェックボックスをチェックする。以降は同様にチェックを実施していく。

## 環境情報

- [ ] OS
  - **記入する**
- [ ] ダウンロードしたバージョン(ハンズオン 1.)
  - **記入する**

## ハンズオン

[ハンズオン資料](../../docs/training/01_deploy_handson/README.md)に従って進めていく。
このissueでは、あくまで進捗管理のためにあるものなので、詳細はハンズオン資料を参照してください。

1. リポジトリの作成&initial commit

- [ ] GitHubにログインし、リポジトリを作成する。
  - [ ] 可視性は`Private`を選択する。
- [ ] 作成したリポジトリをローカルにクローンする。
- [ ] リリースページ(<https://repos.tdctechsupport.com/falcon/examples/hono-faas-basic-webapi-handson/-/releases>)から最新のリリースをダウンロードする。
  - [ ] ダウンロードしたバージョンを上の[環境情報](#環境情報)に記入する。
- [ ] ダウンロードしたzipファイルを解凍し、リポジトリに上書きする。
- [ ] gitリポジトリにコミットする

2. Devcontainerの起動&AWS CLI設定

- [ ] VSCodeを起動し、リポジトリを開く。
- [ ] VSCodeの左下にある`><`アイコンをクリックし、`Reopen in Container`を選択する。
- [ ] 手順に従いSSOアカウントを設定する
- [ ] ハンズオン用AWSアカウントのスイッチロールを設定する
- [ ] `export AWS_PROFILE...`でプロファイル名を設定する
- [ ] `aws sts get-caller-identity`でAWS CLIの設定を確認する

3. terraformやGitHub Actionsのパラメータ設定

- [ ] `terraform/infrastructure/locals.tf`を変更する
- [ ] `terraform/infrastructure/tfvars/dev.tfvars`を変更する
- [ ] `terraform/service/locals.tf`を変更する
- [ ] `terraform/service/tfvars/dev.tfvars`を変更する
- [ ] `.github/workflows/2_dev_deploy.yml`を変更する
- [ ] `.github/workflows/2_review_deploy.yml`を変更する
- [ ] `.github/workflows/3_dev_remove.yml`を変更する
- [ ] `.github/workflows/3_review_remove.yml`を変更する

4. ローカルからのデプロイ

- [ ] Terraform (infrastructure側)をデプロイする
- [ ] アプリケーションのDockerイメージをビルドする
- [ ] DockerイメージをECRにプッシュする
- [ ] Terraform (service側)をデプロイする
- [ ] デプロイしたアプリケーションの動作確認を行う
  - [ ] /にアクセスしたときのレスポンスを確認し、この文の下にスクリーンショットを貼り付ける
    - 確認方法は何でも構いません
    - 例: curl, Postman, ブラウザ

  - [ ] CloudWatchのログを確認し、Lambdaが正常に動作していることを確認し、この文の下にスクリーンショットを貼り付ける

5. アプリの変更

- [ ] uppercaseエンドポイントを追加する
- [ ] OpenAPIのドキュメントを更新する
- [ ] Routeを自動生成する
- [ ] ローカル実行して、期待した動作になることを確認する

6. Terraformのbackend移行&GitHub Actionsの実行

- [ ] GitHub ActionsのIAMロールを作成する
  - [ ] `terraform/infrastructure/tfvars/dev.tfvars`を変更する
  - [ ] Terraform (infrastructure側)をデプロイする

- [ ] TerraformのbackendをS3に移行する
  - [ ] S3にBucketを作る
  - [ ] `terraform/infrastructure/provider.tf`を変更する
  - [ ] `terraform/infrastructure`フォルダで、`terraform init -migrate-state`を実行し、backendを移行する
  - [ ] `terraform/service/provider.tf`を変更する
  - [ ] `terraform/service`フォルダで、`terraform init -migrate-state`を実行し、backendを移行する

- [ ] GitHub Actionsを実行する
  - [ ] 今までの変更をcommitし、GitHubにpushする
  - [ ] GitHub Actionsの`dev deploy`ジョブの`Deploy to dev environment`のログを確認し、スクリーンショットをこの文の下に貼り付ける

7. デプロイ済みアプリケーションの動作確認

- [ ] デプロイしたアプリケーションの動作確認を行う
  - [ ] /uppercaseにアクセスしたときのレスポンスを確認し、この文の下にスクリーンショットを貼り付ける
    - 確認方法は何でも構いません
    - 例: curl, Postman

- [ ] デプロイしたアプリケーションのURLを確認し、この文の下に貼り付ける
  - URL:

8. 完了！

- [ ] アンケートに回答する
  - URL: <https://forms.office.com/r/7WL5KrHBdd>
- [ ] ~"deploy-waiting-review" のラベルを付ける

/assign me