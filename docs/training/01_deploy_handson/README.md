# 構築(デプロイ)ハンズオン資料

## 開発環境構築

- 推奨スペック
  - 4コア以上のCPU
  - メモリ16GB
    - 8GBでも動作は可能です
- Rancher Desktop(WSL2)のインストールには管理者権限が必要です
- ハンズオンの受講にはGitHubアカウントが必要です
  - GitHubアカウントをお持ちでない方は、GitHubの[アカウント作成ページ](https://github.com/signup)からアカウントを作成してください。
    - メールアドレスはTDC社員はTDCのメールアドレスを利用してください。
      - BPの方は指示を仰いでください。
    - アカウント登録後は可能な限り二要素認証を有効にしてください。

### インストール

必要なツールのインストールをします

- Git
  - Windows: <https://git-scm.com/download/win>
    ![git インストールサイト](./assets/installation/git/docs.png)
    ![git インストール](./assets/installation/git/install.png)
  - Mac: <https://git-scm.com/download/mac>
  - メンテナが利用しているバージョン: `git version 2.45.2.windows.1`

インストール後に以下のコマンドを実行してください

- `git config --global core.autocrlf false`

- Rancher Desktop(WSL)
  - ※ただし、既にDocker Desktopをインストールしている場合は入れないようにしてください
  - <https://rancherdesktop.io/>
    ![Rancher-Desktop web](./assets/installation/rancher_desktop/web.png)
  - メンテナが利用しているバージョン: `1.18.2`
  - インストール後にPCを*再起動*してください
    - ※再起動しないとRancher Desktopが起動しません

- Visual Studio Code
  - <https://code.visualstudio.com/>
  - メンテナが利用しているバージョン: `1.99.3(user setup)`

- Visual Studio Code 拡張機能
  - devcontainer拡張機能`ms-vscode-remote.remote-containers`
    - 拡張機能から検索する場合は以下画面を参照してください
      - ![devcontainer](./assets/installation/vscode_extensitons/dev_containers.png)
      - CLI でインストールする際は以下コマンドを実行してください
        - `code --install-extension ms-vscode-remote.remote-containers`

また、インストールが終わった時点で空き容量がぎりぎりではないか確認してください。10GBくらいは最低空けておいてください。

## リポジトリの整備

- 個人用(もしくはPJ用)のリポジトリを作成します。
  - [https://github.com/new](https://github.com/new)にアクセスしてください。(新規リポジトリの作成画面が開きます)
  - Ownerに自分のアカウント、Repository nameに任意の名前を入力し、リポジトリの可視性を`Private`にします。`Add a README file`にチェックを付け、`Create Repository`をクリックしてください。
    ![GitHub Create PJ](./assets/github/create_pj.png)
- 上記手順で作成したリポジトリをローカルにcloneします。
  - HTTPSでクローンのURLをコピーします。
    ![GitHub Copy PJ URL](./assets/github/copy_pj_url.png)
  - VSCodeを開き、下記コマンドを実行します。
    - `git clone <コピーしたURL>`
    - 下記のような表示があれば成功です。
      ![Clone操作](./assets/github/new_clone.png)
      - PJによってプロキシ設定を行っている場合は下記コマンドを実行してください。
        - `git clone -c http.proxy="" <コピーしたURL>`
- アセットファイルを先ほど作成したリポジトリに反映します。

<!-- リリースページにアクセスできないメンバがいる場合はTeams等で配布すること -->
- Visual Studio Codeでリポジトリのディレクトリを開きます
    ![Zipの中身のコピー&ペースト](./assets/gitlab/paste_zip.png)
- 個人用リポジトリに反映します。

  - CLIの場合は以下

    ```sh
      git add .
      git commit -m "リポジトリの新規作成"
      git push
    ```

  - この時認証エラーなどが発生した場合は下記コマンドを実行してください。

    ```sh
      git commit -m "リポジトリの新規作成" --no-verify
      git push --no-verify
    ```

ここまでの事前準備が完了しているかを確認できるスクリプトを使用して準備状況を確認しましょう
リポジトリの以下のファイルを使用してみてください

- tools/check_pre_setup.bat (windows向け)
  - `/tools/training/check_pre_setup.bat`
- tools/check_pre_setup.sh (Linux/mac向け)
  - `/tools/training/check_pre_setup.sh`

### devcontainerの起動

(VSCodeのスクショも貼りたいかもしれない)
`Rancher Desktop`を起動後、VSCode の左下の`><`ボタンを押下し、`Reopen in Container`を押下することで起動することができます。
初回の起動は時間がかかりますが、2回目以降は早く起動します。

## 初回デプロイ(手動)

クラウドへのサービスのデプロイは[Terraform](https://developer.hashicorp.com/terraform)を使用します。

### アーキテクチャ図

FaaSシードは以下のアーキテクチャで構成されています。
ここからはこれらのサービスをデプロイしていきます。

![アーキテクチャ図](../../architecture-with-dev.drawio.png)

### AWS認証情報の設定

AWS CLIを使用するための認証情報を設定します。
以下はハンズオンの手順となりますが、実際にPJで利用する際などは各PJのAWSアカウントに合わせて設定してください。
また、ハンズオンで利用しているdevcontainerは、リビルドを行うと`~/.aws`の設定が消えてしまうため、毎回設定を行う必要がある為注意が必要です。

#### AWS SSOの設定

以下のコマンドを実行して、configファイルを開きます。

```sh
code ~/.aws/config
```

そして、以下のように記載します。

<!-- TODO BP向けの場合URLとaccount_idが異なる為、後ほど書き方を修正 -->

```toml
[profile tdc]
sso_start_url = https://tdc-guest.awsapps.com/start
sso_region = ap-northeast-1
sso_account_id = 908027409298
sso_role_name = default

[profile handson-raw]
region=ap-northeast-1
role_arn=arn:aws:iam::059475411388:role/hono-faas-basic-webapi-handson
source_profile=tdc
cli_pager=

[profile handson]
credential_process = aws configure export-credentials --profile "handson-raw"
region=ap-northeast-1
```

次に、以下のコマンドを実行して、SSOの認証を行います。

```sh
aws sso login --profile tdc
```

ブラウザが立ち上がり、SSOの認証を行います。
ログインが完了すると、もともとのターミナルに戻り、`Successfully logged into Start URL: https:&#x2F;&#x2F;tdc-guest.awsapps.com&#x2F;start`と表示されます。

そして、bashにて`AWS_PROFILE`環境変数を設定します。

```sh
export AWS_PROFILE=handson
```

これにより、ハンズオンに使用するAWSアカウントでコマンドなどが実行できるようになります。この変数の設定は、新しくターミナルを開き直したり、devcontainerを再起動したりすると消えてしまうので、毎回実行する必要がありますので覚えておいてください。

最後に、以下のコマンドを実行して、AWS CLIの設定が正しく行われているか確認します。

```sh
aws sts get-caller-identity
```

### サービス名の設定

初回デプロイ前に、各個人によって異なるサービス名やドメインの設定を行っていきます。
以下のファイルの値を書き替えてください。

`#{社員番号}`は自身の社員番号に置き換えてください。
例: `faas-#{社員番号}` → `faas-t2021026`

- terraform/infrastructure/locals.tf

  ```diff
   locals {
  -   project = "faas-basic-web-api-test"
  +   project = "faas-#{社員番号}"
  ```

- terraform/infrastructure/tfvars/dev.tfvars

  ```diff
  - domain          = "basic-web-api.faas-handson.cnt-tdc.com"
  + domain          = "faas-#{社員番号}.faas-handson.cnt-tdc.com"
  - route53_zone_id = "Z0309125282JE1AW6V7Q6"
  + route53_zone_id = "Z081696930L1LECB0BFZF"

   # GitHub Actions 用の設定（必要になったらコメントアウトを解除して使用してください）
  - # github_owner                = "GitHubユーザー名"
  - # github_repo                 = "GitHubリポジトリ名"
  + github_owner                = "#{GitHubユーザー名}"
  + github_repo                 = "#{GitHubリポジトリ名}"
  ```

- terraform/service/locals.tf

  ```diff
   locals {
  -   project = "faas-basic-web-api-test"
  +   project = "faas-#{社員番号}"
  ```

- terraform/service/tfvars/dev.tfvars

  ```diff
  - route53_zone_id = "Z0309125282JE1AW6V7Q6"
  + route53_zone_id = "Z081696930L1LECB0BFZF"
  ```

- .github/workflows/2_dev_deploy.yml

  ```diff
   deploy:
     uses: ./.github/workflows/0_deploy.yml
     permissions:
       id-token: write
       contents: read
       actions: read
     with:
       env: dev
       image_tag: $
  -    assume_role: $
  -    aws_region: $
  -    repository: $
  +    assume_role: arn:aws:iam::059475411388:role/faas-#{社員番号}-github-oidc
  +    aws_region: ap-northeast-1
  +    repository: faas-#{社員番号}-lambda-repository-dev
  ```

- .github/workflows/2_review_deploy.yml

  ```diff
   deploy:
     uses: ./.github/workflows/0_deploy.yml
     permissions:
       id-token: write
       contents: read
       actions: read
     with:
       env: dev
       image_tag: $
  -    assume_role: $
  -    aws_region: $
  -    repository: $
  +    assume_role: arn:aws:iam::059475411388:role/faas-#{社員番号}-github-oidc
  +    aws_region: ap-northeast-1
  +    repository: faas-#{社員番号}-lambda-repository-dev
  ```

- .github/workflows/3_dev_remove.yml

  ```diff
   remove:
     uses: ./.github/workflows/0_remove.yml
     permissions:
       id-token: write
       contents: read
       actions: read
     with:
       env: dev
       image_tag: $
  -    assume_role: $
  -    aws_region: $
  +    assume_role: arn:aws:iam::059475411388:role/faas-#{社員番号}-github-oidc
  +    aws_region: ap-northeast-1
  ```

- .github/workflows/3_review_remove.yml

  ```diff
   remove:
     uses: ./.github/workflows/0_remove.yml
     permissions:
       id-token: write
       contents: read
       actions: read
     with:
       env: dev
       image_tag: $
  -    assume_role: $
  -    aws_region: $
  +    assume_role: arn:aws:iam::059475411388:role/faas-#{社員番号}-github-oidc
  +    aws_region: ap-northeast-1
  ```

- 補足
  - 本来カスタムドメインを利用するときは、Route53のホストゾーンとAWS Certificate Manager(ACM)の証明書が必要になります。証明書の発行に関して詳しくはAWSの公式ドキュメントを参照してください。ハンズオンでは手順の簡略化のため、事前に発行したものを利用しています。

ここまでの設定が完了しているかを確認できるスクリプトを使用して準備状況を確認しましょう

以下のスクリプトを実行してみてください（どのディレクトリからでも以下の名前で実行できます）

```sh
check_setup_progress.sh
```

### 実行

#### Terraform (infrastructure)

まず、アプリケーションの構築に必要なリソースを[Terraform](https://www.terraform.io/)を利用してデプロイします。

```sh
cd terraform/infrastructure/
terraform init
# terraform plan
terraform apply -var-file ./tfvars/dev.tfvars
# 元のディレクトリに戻る
cd -
```

#### Docker

次に、Lambdaで利用するコンテナイメージをビルドします。ビルドしたイメージは先ほどTerraformでデプロイしたECRにpushするため、ECRのページを開き、プッシュコマンドを表示して実行しましょう。

<!--
  TODO 正式なアカウントが発行されたら手順をもう少し充実させる/リンク飛ばす
  TODO BP向けの手順も書く
-->
<!-- まず、AWSアカウントにログインします。ハンズオン実施の方は、SSOでのログインになるため、まずはこちらの手順でログインを行ってください。 -->
まず、AWSアカウントにログインします。ハンズオン実施の方は、SSOでのログインになるため、まずは[こちら](https:&#x2F;&#x2F;tdc-guest.awsapps.com&#x2F;start/#/console?account_id=908027409298&role_name=default)にアクセスし、ログインを行ってください。
その状態で、[こちら](https://signin.aws.amazon.com/switchrole?roleName=hono-faas-basic-webapi-handson&account=059475411388)にアクセスすると、以下のような画面がでます。`Switch Role`ボタンを押して、ハンズオンで使うアカウントのロールにスイッチロールします。

![Switch Role](./assets/aws/switch_role.png)

その後、ECRのリポジトリのページを開きます。

![ECRに遷移](./assets/aws/ecr_search.png)

自身の社員番号を含むリポジトリを選択し、プッシュコマンドの表示をクリックすると、以下のようなダイアログが出てくるので、ここに従ってビルド & プッシュを実行します。(**Windowsユーザーの方も macOS/Linuxの手順を使ってください。**)
また、`docker build`のコマンドは引数に、`--provenance false -f ./dockerfiles/lambda.Dockerfile`を追加してください。

![ecr_push_command](./assets/aws/ecr_push_command.png)

#### Terraform (service)

最後に再度[Terraform](https://www.terraform.io/)を利用してLambdaやAPI Gateway等のデプロイを行います。
`terraform apply`のコマンドの実行の際に`var.image_tag`を聞かれますが、聞かれた場合はコマンドで打った値である、`latest`を入力してください。

```sh
cd terraform/service/
terraform init
# terraform plan
terraform apply -var-file ./tfvars/dev.tfvars
# 元のディレクトリに戻る
cd -
```

### 結果

それでは、デプロイしたアプリを確認しましょう。
まずは、`dev.faas-#{社員番号}.faas-handson.cnt-tdc.com`に`https://`を付けてアクセスしてみましょう。
以下のようにapiのURLがそのまま帰ってくるようなAPIが実行されます。
この処理は、`src/app/route/index.ts`に実装されており、他にも`/hello`等のエンドポイントも実際に実行できる様子が分かります。
![deployed_api_index_return](./assets/deployed_api_index_return.png)

では、アプリ自体の確認ができたところで、実際にデプロイしたリソースと、ログを見に行きましょう。
AWSマネジメントコンソールの画面で Lambdaに行き、faas-#{社員番号}-api-devという名前のLambda関数にアクセスします。(例: `faas-t2021026-api-dev`)
このように自分のAPIに利用しているLambdaデプロイされていることが分かります。
モニタリングのタブに行き、`CloudWatchログを表示`のボタンを押しましょう。
![lambda_monitoring_log](./assets/aws/lambda_monitoring_log.png)
ログストリームを選択すると以下のようにログが出力されていることが分かります。
![cloudwatch_logs](./assets/aws/cloudwatch_logs.png)

## アプリの変更

### エンドポイント実装

今回は試しに、アルファベットの文字列を受け取って大文字にして返す、 `/uppercase`エンドポイントを実装してみましょう。

#### 実装

`src/app/route/index.ts`を参考にし、実装を進めます。今回はコアロジック以外の部分を提供しますので、以下の提供部分に、uppercaseに変換するロジックを実装してみましょう。

```ts
import { createRoute, z } from "@hono/zod-openapi";

import type { Env } from "@/middleware.js";
import type { RouteHandler } from "@hono/zod-openapi";

import { validationError } from "@/error.js";

const postRequestBody = z
  .object({
    input: z
      .string()
      .nonempty()
      .openapi({ examples: ["hello world"] }),
  })
  .openapi("uppercasePostRequestParams", {});

const postResponse = z
  .object({
    output: z.string().nonempty(),
  })
  .openapi({
    examples: [
      {
        output: "HELLO WORLD",
      },
    ],
  });

const postRoute = createRoute({
  path: "/uppercase",
  method: "post",
  operationId: "uppercasePost",
  description: "UpperCaseに変換します",
  tags: ["all"],
  request: {
    body: {
      content: {
        "application/json": {
          schema: postRequestBody,
        },
      },
      required: true,
    },
  },
  responses: {
    200: {
      description: "OK",
      content: {
        "application/json": {
          schema: postResponse,
        },
      },
    },
    ...validationError,
  },
});

// TODO: メインロジックを実装する(現在は仮で"test"を返す実装)
export const postHandler: RouteHandler<typeof postRoute, Env> = (c) => {
  const { input } = c.req.valid("json");

  return c.json({
    output: "test",
  });
};

export const routePair = [
  {
    route: postRoute,
    handler: postHandler,
  },
] as const;
```

※ コーディング中によくわからないエラーが表示されるときはVSCodeのコマンドパレットからTSサーバーやESlintサーバーを再起動すると直る場合があります。
`Ctrl` + `Shift` + `P` → `TS` や `ESLint`と打ち込み、以下の画像の2つを選ぶ。
![restert_extension_server](./assets/restert_extension_server.png)

#### OpenAPI定義生成

実装が終わったら、OpenAPIの定義を生成してみましょう。今回のライブラリでは、実装からOpenAPIの定義を生成する仕組みになっているため、以下のコマンドを実行します。

```sh
npm run generateOpenAPI
```

#### Route自動生成

次に、APIパスのルーティングの自動生成を行います。以下のコマンドを実行します。

```sh
npm run generateRoute
```

これにより、`tools/generateRoute.ts`が実行され、`src/_route.ts`に自動でルーティングの定義が追加されます。

## ローカル実行

参考資料: [app-execution.md](../1.coding/3.app-execution.md)

実装したらそのエンドポイントの動作確認をする必要があります。まずは、ローカルで起動して確認してみましょう。
ローカルで実行するコマンドは以下です。

```sh
npm run dev
```

これによりローカルで開発サーバーが起動します。この開発サーバーはdevcontainer内だけでなく、ローカルのホスト側(Windows/Mac)側からも接続が出来ます。
URLは基本的には`http://localhost:8787`になります。
テストするリクエストを送るツールにはPostman等でも良いですが、ここでは、bashでcurlコマンドでテストする記法とPowerShellでテストする記法を示します。

- curl

```sh
curl -X POST "http://localhost:8787/uppercase" \
     -H "Content-Type: application/json" \
     -d '{"input": "hello world"}'
```

- powershell

```powershell
Invoke-WebRequest -Uri "http://localhost:8787/uppercase" -Method Post -ContentType "application/json" -Body '{"input": "hello world"}'
```

## CICDでのデプロイ

実装が終わったらいよいよデプロイして、環境に反映させてみましょう。
ローカルでのデプロイもできますが、ここでは、CI/CDによるデプロイを試します。

### S3バケットの準備

CI/CDでTerraformを使用する場合は[stateファイル](https://developer.hashicorp.com/terraform/language/state)をリモートで管理する必要があり、
本アセットではAmazon S3バケット（以下S3バケット）の使用を推奨しています。

まずはバケットを作ります。

以下のコマンドを実行してください。

```sh
aws s3api create-bucket --bucket faas-{社員番号}-remote-state --create-bucket-configuration "LocationConstraint=ap-northeast-1"
```

### IAM権限の設定

次に、GitHub ActionsからTerraformを実行するためのIAMロールを設定します。

以下のファイルのコメントアウトされている箇所を修正してください。
これにより、先ほど作成したS3バケットへのアクセス権をGitHub Actionsからの実行に許可します。

- terraform/infrastructure/tfvars/dev.tfvars

  ```diff
   # GitHub Actions 用の設定（必要になったらコメントアウトを解除して使用してください）
   github_owner                = "GitHubユーザー名"
   github_repo                 = "GitHubリポジトリ名"
  - # remote_state_bucket_name    = "リモートステート用バケット名"
  + remote_state_bucket_name    = "faas-${社員番号}-remote-state"
  ```

その後、以下のコマンドでIAMの変更を適用してください。

```sh
cd terraform/infrastructure
terraform apply -var-file ./tfvars/dev.tfvars
cd -
```

### Terraformの準備(infrastructure)

[S3バケットの準備](#s3バケットの準備)の手順で作成したS3バケットにTerraform stateを保存する設定を追加します。

以下のファイルのコメントアウトされている箇所を修正してください。

- terraform/infrastructure/provider.tf

  ```diff
  - # backend "s3" {
  - #   bucket = "faas-basic-web-api-test-tf-state"
  - #   key    = "dev/infrastructure.tfstate"
  - #   region = "ap-northeast-1"
  - # }
  + backend "s3" {
  +   bucket = "faas-#{社員番号}-remote-state"
  +   key    = "dev/infrastructure.tfstate"
  +   region = "ap-northeast-1"
  + }
  ```

その後、以下のコマンドでローカルのstateファイルをS3にアップロードしてください。

```sh
cd terraform/infrastructure
terraform init -migrate-state
cd -
```

### Terraformの準備(service)

service側でも同様に変更します。

以下のファイルのコメントアウトされている箇所を修正してください。

- terraform/service/provider.tf

  ```diff
  - # backend "s3" {
  - #   bucket = "faas-basic-web-api-test-tf-state"
  - #   key    = "dev/service.tfstate"
  - #   region = "ap-northeast-1"
  - # }
  + backend "s3" {
  +   bucket = "faas-#{社員番号}-remote-state"
  +   key    = "dev/service.tfstate"
  +   region = "ap-northeast-1"
  + }
  ```

その後、以下のコマンドでローカルのstateファイルをS3にアップロードしてください。

```sh
cd terraform/service
terraform init -migrate-state
cd -
```

### mainにcommit/マージしてデプロイ

では、先ほどの変更をコミットして、mainにpushしましょう。本来複数人での開発の場合は、新しくブランチを切り、MR(マージリクエスト)を発行してmainにマージするという流れですが、今回は、直接コミットし、pushします。
CLI/VSCodeどちらでも構いませんのでお好みの手順でpushまで行ってください。

- GitHub Actions上のログについて
  GitHub 上の`Actions`タブから完了している`dev deploy`workflowのログから確認できます。

  1. 最初に作成したGitHubの個人用(もしくはPJ用)のリポジトリの「Actions」タブからGitHub Actionsの実行履歴画面を表示し、「dev deploy」と表示されている履歴をクリックします。
  ![GitHub Actionsの実行履歴画面](./assets/github/actions/overview.png)
  2. 「Deploy to dev environment」と表示されているアコーディオンをクリックし、ログ確認します。
  ![デプロイジョブの詳細ログ](./assets/github/actions/dev_deploy_detail.png)

デプロイが完了したら、デプロイしたアプリに向かってもリクエストを投げてみましょう。[結果](#結果)のセクションのように、URLのドメインを取り出し、例えば以下のようにリクエストを送ります。

- curl

```sh
curl -X POST "https://dev.faas-t2021026.faas-handson.cnt-tdc.com/uppercase" \
     -H "Content-Type: application/json" \
     -d '{"input": "hello world"}'
```

- powershell

```powershell
Invoke-WebRequest -Uri "https://dev.faas-t2021026.faas-handson.cnt-tdc.com/uppercase" -Method Post -ContentType "application/json" -Body '{"input": "hello world"}'
```

### 終了時

ハンズオンを終える際や、サービスの提供を終了する際は、以下のコマンドでデプロイしているサービスを削除してください。

```sh
# terraform(service)
cd terraform/service/
# ハンズオンの際はinit不要
terraform init
terraform destroy -var-file ./tfvars/dev.tfvars

# terraform(infrastructure)
cd ../infrastructure/
# ハンズオンの際はinit不要
terraform init
terraform destroy -var-file ./tfvars/dev.tfvars

# S3バケットの削除
aws s3 rm s3://faas-#{社員番号}-remote-state --recursive
aws s3api delete-bucket --bucket faas-#{社員番号}-remote-state --region ap-northeast-1

# 元のディレクトリに戻す
cd -
```
