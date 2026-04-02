# Langflow on Cloud Run

[Langflow](https://github.com/langflow-ai/langflow) を Google Cloud Run 上にデプロイするための構成です。

## 構成

```
.
├── Dockerfile          # Langflow コンテナイメージ
├── deploy.sh           # デプロイスクリプト
└── infra/              # Terraform モジュール
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    ├── terraform.tfvars.example
    └── modules/
        ├── artifact_registry/  # Docker イメージ保存先
        └── cloud_run/          # Cloud Run サービス・IAM
```

## 前提条件

以下のツールがインストール済みであること。

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [Docker](https://docs.docker.com/get-docker/)
- [Google Cloud CLI (`gcloud`)](https://cloud.google.com/sdk/docs/install)

GCP の認証が済んでいること。

```bash
gcloud auth login
gcloud auth application-default login
```

## デプロイ手順

Artifact Registry が存在しない状態では Cloud Run のデプロイが失敗するため、2段階に分けて実行します。

### Stage 1: Artifact Registry の作成 & Docker イメージのプッシュ

```bash
./deploy.sh stage1 --project-id YOUR_PROJECT_ID
```

内部で行う処理:

1. `terraform apply -target=module.artifact_registry` で Artifact Registry を作成
2. `gcloud auth configure-docker` で Docker 認証を設定
3. `docker build` でイメージをビルド
4. `docker push` でイメージを Artifact Registry にプッシュ

### Stage 2: Cloud Run へのデプロイ

```bash
./deploy.sh stage2 --project-id YOUR_PROJECT_ID
```

内部で行う処理:

1. `terraform apply` で Cloud Run サービス・サービスアカウント・IAM を作成
2. デプロイ完了後にサービス URL を表示

---

2段階をまとめて実行することもできます。

```bash
./deploy.sh all --project-id YOUR_PROJECT_ID
```

## オプション

| オプション | 短縮形 | デフォルト | 説明 |
|-----------|--------|-----------|------|
| `--project-id` | `-p` | （必須） | GCP プロジェクト ID |
| `--region` | `-r` | `asia-northeast1` | デプロイ先リージョン |
| `--image-tag` | `-t` | `latest` | Docker イメージタグ |
| `--public` | | （なし） | 未認証アクセスを許可する |

### 使用例

```bash
# タグを指定してデプロイ
./deploy.sh all --project-id my-project --image-tag v1.0.0

# 東京リージョン・パブリックアクセス許可
./deploy.sh all --project-id my-project --region asia-northeast1 --public

# stage1 のみ（イメージプッシュまで）
./deploy.sh stage1 --project-id my-project --image-tag v1.0.0

# stage2 のみ（Cloud Run デプロイ）
./deploy.sh stage2 --project-id my-project --image-tag v1.0.0
```

## Terraform 変数のカスタマイズ

`infra/terraform.tfvars.example` をコピーして直接編集することもできます。
`deploy.sh` 実行時は `terraform.tfvars` が自動生成されます。

```bash
cp infra/terraform.tfvars.example infra/terraform.tfvars
# 編集後
cd infra
terraform init
terraform apply
```

主な変数:

| 変数 | デフォルト | 説明 |
|------|-----------|------|
| `cpu` | `2` | インスタンスあたりの CPU 数 |
| `memory` | `4Gi` | インスタンスあたりのメモリ |
| `min_instance_count` | `0` | 最小インスタンス数（0 = コールドスタートあり） |
| `max_instance_count` | `3` | 最大インスタンス数 |
| `request_timeout` | `300` | リクエストタイムアウト（秒） |
| `allow_public_access` | `false` | 未認証アクセスの許可 |

## インフラの削除

```bash
cd infra
terraform destroy
```
