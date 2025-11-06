# CI/CD ワークフロー

## 概要

本リポジトリのCI/CDは以下の順序で動作する

1. 1_check.yml
  - コードのlint及びユニットテストを実施する
  - トリガー: mainへのプルリクエストまたはプッシュ
2. 2_review_deploy.yml
  - マージ前のイメージを使用してAWSにリソースをデプロイする
  - 作業ブランチを指定することで、開発中のコードをデプロイする
  - トリガー: 手動
3. 3_review_remove.yml
  - 2_review_deploy.ymlでデプロイしたAWSリソースを削除する
  - トリガー: 手動
4. 2_${stage}_deploy.yml
  - 事前にビルドされたイメージを使用してAWSにリソースをデプロイする
  - トリガー: mainへのプルリクエストのマージまたはプッシュ
5. 3_${stage}_remove.yml
  - CI/CDでデプロイしたAWSリソースを削除する
  - トリガー: 手動

## 使用方法

（WIP）

## コーディング規約

### ファイル名

- フォーマットは以下とする
  - ステージ番号_ワークフロー名
- ステージ番号は`1`開始とし、[再利用可能なワークフロー](https://docs.github.com/ja/actions/sharing-automations/reusing-workflows)については`0`を使用することとする
- ワークフロー名は`スネークケース`とする


## テスト

### 実施方法

[act](https://github.com/nektos/act)を使用してローカル環境でテストします

devcontaierで使用できるよう対応予定ですが、現在は未対応です
（DinDできるか確認が必要）

VS Code拡張である[GitHub Local Actions](https://sanjulaganepola.github.io/github-local-actions-docs/)を使用するとGUIでテストが可能です

### 前提条件

- `terraform/infrastructure`にて`terraform apply`を実行済みであること
  - 実行時、tfvarに`enable_github_actions_debug = true`を設定していること
- .envを用意しておくこと
  - `aws sts`コマンドでAWSへアクセスする一次認証情報を取得して設定すること
  - スイッチするロールは`terraform/infrustracture`実行時に作成されたOIDC用のロールを指定すること
    ```shell
    # コマンド例
    aws sts assume-role --role-arn ${terraform/infrastructure/tfexport/dev.ymlのiam.role.github_oidc.arnの値} \
      --role-session-name "server-less-cicd-test"
    ```
  - 以下の値を.envファイルに設定すること
    - AWS_ACCESS_KEY_ID
    - AWS_SECRET_ACCESS_KEY
    - AWS_SESSION_TOKEN
    - AWS_REGION