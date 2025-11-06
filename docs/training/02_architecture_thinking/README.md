# サーバレスアーキテクチャ設計演習

## 概要

本演習は、API Gateway + Lambda構成において発生する制約を理解し、長時間実行処理に対応するためのサーバレスアーキテクチャ設計を学習することを目的としています。

## 背景

### API Gatewayの制約事項

Amazon API Gatewayは以下の制約を持ちます：

- **統合タイムアウト**: 最大30秒
- **ペイロードサイズ制限**: 10MB
- **レスポンスタイムアウト**: クライアントとの接続において最大30秒

これらの制約により、1分以上の処理時間を要する業務処理では、標準的な同期型のREST API設計では対応できません。

## 実験：API Gateway制限の確認

### 長時間処理エンドポイントの動作確認

提供されているサンプルコードを用いて、API Gatewayのタイムアウト制限を実際に体験します。

**サンプルコード**: `./src/route/longProcess.ts`

このサンプルコードを自身のsrc配下に移動してデプロイし、実際にどうなるか確認してください。
このエンドポイントは意図的に60秒間の処理時間を設定しており、API Gatewayの30秒制限によりタイムアウトエラーが発生することを確認できます。

### 動作確認手順

以下のcurlコマンドを実行して、タイムアウト動作を確認してください：

```bash
# デプロイ後のAPI Gateway経由での確認
curl -X POST https://your-api-gateway-domain/long-process \
  -H "Content-Type: application/json" \
  -d '{"id": "12345678-1234-1234-1234-123456789012"}'
```

**期待される結果**:
- ローカル実行: 60秒後に正常なレスポンス
- API Gateway経由: 30秒後にタイムアウトエラー（502 Bad Gateway等）

## 演習課題

### 課題内容

API Gatewayの制約下において、1分以上の処理時間を要する業務処理を実現するためのアーキテクチャを設計してください。

### 設計制約

- **利用可能サービス**: 研修で紹介された以下のAWSサービスから選択
  - Amazon API Gateway
  - AWS Lambda
  - Amazon SQS
  - Amazon SNS
  - Amazon DynamoDB
  - Amazon S3
  - Amazon EventBridge
  - AWS Step Functions

### 成果物

1. **アーキテクチャ図** (draw.io形式)
   - サービス間の関係性
   - データフロー

