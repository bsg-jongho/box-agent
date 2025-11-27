# AWS BOX Program Chatbot Infrastructure

GCP Discovery Engine 기반의 챗봇 인프라를 Terraform으로 프로비저닝합니다.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Terraform Managed                        │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐      ┌─────────────────────────────┐  │
│  │ Cloud Storage   │      │ Discovery Engine            │  │
│  │ (Static Host)   │      │                             │  │
│  │                 │      │  ┌───────────┐              │  │
│  │  index.html     │─────▶│  │ Search App│              │  │
│  │  (Widget Code)  │      │  │ + GenAI   │              │  │
│  │                 │      │  └─────┬─────┘              │  │
│  └─────────────────┘      │        │                    │  │
│                           │  ┌─────▼─────┐              │  │
│                           │  │ Data Store│              │  │
│                           │  │  (Empty)  │              │  │
│                           │  └───────────┘              │  │
│                           └─────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼ [MANUAL STEP REQUIRED]
                    ┌─────────────────┐
                    │ Google Drive    │
                    │ OAuth 연동      │
                    └─────────────────┘
```

## Quick Start

```bash
# 1. 변수 파일 생성
cp terraform.tfvars.example terraform.tfvars
# terraform.tfvars 편집하여 project_id 설정

# 2. 초기화 및 배포
terraform init
terraform plan
terraform apply

# 3. 출력 확인
terraform output website_url
```

## Prerequisites

- Terraform >= 1.14.0
- GCP 프로젝트 및 인증
- 필요 API: `discoveryengine.googleapis.com`, `storage.googleapis.com`

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| project_id | GCP Project ID | `string` | - | yes |
| region | GCP region | `string` | `"us-central1"` | no |
| location | Discovery Engine location | `string` | `"global"` | no |
| data_store_id | Data Store ID | `string` | `"box-chatbot-datastore"` | no |
| engine_id | Search Engine ID | `string` | `"box-chatbot-engine"` | no |
| bucket_name | Storage bucket name | `string` | `null` (auto) | no |

## Outputs

| Name | Description |
|------|-------------|
| website_url | Chatbot website URL |
| data_store_id | Discovery Engine Data Store ID |
| engine_id | Discovery Engine Search Engine ID |
| bucket_name | Cloud Storage bucket name |
| console_widget_path | GCP Console path for widget configuration |

## Post-Deployment

### [MANUAL STEP REQUIRED] Google Drive 연동

1. GCP Console > Agent Builder > Data Stores
2. `box-chatbot-datastore` 선택
3. Data sources > Add data source > Google Drive
4. OAuth 동의 화면 설정 및 폴더 연결

## Module Structure

```
terraform/
├── main.tf              # Provider, module calls
├── variables.tf         # Input variables
├── outputs.tf           # Output definitions
├── versions.tf          # Version constraints
├── backend.tf           # Terraform Cloud backend
├── modules/
│   ├── discovery-engine/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── static-website/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── templates/
    └── index.html.tpl   # Widget template
```
