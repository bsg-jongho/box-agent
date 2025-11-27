# Terraform Outputs Contract: AWS BOX Program Chatbot Infrastructure

**Date**: 2025-11-27
**Branch**: `001-box-chatbot`

## Overview

IaC 프로젝트에서 "contracts"는 Terraform 모듈의 출력값(outputs)으로 정의됩니다. 이 문서는 각 모듈과 루트 모듈의 출력 인터페이스를 명세합니다.

## Root Module Outputs

루트 모듈(`terraform/`)에서 제공하는 최종 출력값입니다.

| Output Name | Type | Description | Example Value |
|-------------|------|-------------|---------------|
| `website_url` | string | 챗봇 웹페이지 접속 URL | `https://storage.googleapis.com/{bucket}/index.html` |
| `data_store_id` | string | Discovery Engine Data Store ID | `box-chatbot-datastore` |
| `engine_id` | string | Discovery Engine Search Engine ID | `box-chatbot-engine` |
| `bucket_name` | string | Cloud Storage 버킷 이름 | `{project_id}-box-chatbot` |
| `console_widget_path` | string | GCP Console 위젯 설정 경로 | `projects/{project}/locations/{location}/collections/default_collection/engines/{engine_id}` |

## Module: discovery-engine

Discovery Engine 리소스를 관리하는 모듈의 출력값입니다.

### Inputs (Variables)

| Variable | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `project_id` | string | Yes | - | GCP 프로젝트 ID |
| `location` | string | No | `"global"` | Discovery Engine 위치 |
| `data_store_id` | string | No | `"box-chatbot-datastore"` | Data Store 고유 ID |
| `engine_id` | string | No | `"box-chatbot-engine"` | Search Engine 고유 ID |
| `display_name` | string | No | `"BOX Program Chatbot"` | 표시 이름 |

### Outputs

| Output Name | Type | Source | Description |
|-------------|------|--------|-------------|
| `data_store_name` | string | `google_discovery_engine_data_store.main.name` | Data Store 전체 리소스 경로 |
| `data_store_id` | string | `google_discovery_engine_data_store.main.data_store_id` | Data Store ID |
| `engine_name` | string | `google_discovery_engine_search_engine.main.name` | Search Engine 전체 리소스 경로 |
| `engine_id` | string | `google_discovery_engine_search_engine.main.engine_id` | Search Engine ID |
| `widget_config_id` | string | computed | 위젯 configid (형식: `{project}_{location}_{collection}_{engine}`) |

## Module: static-website

Cloud Storage 정적 웹사이트를 관리하는 모듈의 출력값입니다.

### Inputs (Variables)

| Variable | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `project_id` | string | Yes | - | GCP 프로젝트 ID |
| `bucket_name` | string | No | `"{project_id}-box-chatbot"` | 버킷 이름 |
| `location` | string | No | `"US"` | 버킷 위치 |
| `widget_config_id` | string | Yes | - | Discovery Engine 위젯 configid |

### Outputs

| Output Name | Type | Source | Description |
|-------------|------|--------|-------------|
| `bucket_name` | string | `google_storage_bucket.website.name` | 생성된 버킷 이름 |
| `bucket_url` | string | `google_storage_bucket.website.url` | 버킷 URL (gs://...) |
| `website_url` | string | computed | 웹사이트 접속 URL |
| `index_object_url` | string | `google_storage_bucket_object.index.media_link` | index.html 다운로드 URL |

## Inter-Module Dependencies

모듈 간 데이터 흐름을 정의합니다.

```
┌─────────────────────────────────┐
│ Root Module (terraform/)        │
│                                 │
│  ┌───────────────────────────┐  │
│  │ module.discovery_engine   │  │
│  │                           │  │
│  │ outputs:                  │  │
│  │  - widget_config_id ──────┼──┼──┐
│  │  - data_store_id          │  │  │
│  │  - engine_id              │  │  │
│  └───────────────────────────┘  │  │
│                                 │  │
│  ┌───────────────────────────┐  │  │
│  │ module.static_website     │  │  │
│  │                           │  │  │
│  │ inputs:                   │  │  │
│  │  - widget_config_id ◄─────┼──┼──┘
│  │                           │  │
│  │ outputs:                  │  │
│  │  - website_url            │  │
│  │  - bucket_name            │  │
│  └───────────────────────────┘  │
│                                 │
│ Root outputs:                   │
│  - website_url                  │
│  - data_store_id                │
│  - engine_id                    │
│  - bucket_name                  │
│  - console_widget_path          │
└─────────────────────────────────┘
```

## Output Sensitivity

민감 정보 처리 방침입니다.

| Output | Sensitive | Reason |
|--------|-----------|--------|
| `website_url` | No | 공개 URL |
| `data_store_id` | No | 리소스 식별자 |
| `engine_id` | No | 리소스 식별자 |
| `bucket_name` | No | 공개 버킷 |
| `console_widget_path` | No | 콘솔 경로 |

**Note**: 이 프로젝트에는 민감한 출력값이 없습니다. 모든 리소스는 공개 접근을 허용합니다.

## Usage Example

```hcl
# Root module 사용 예시
module "box_chatbot" {
  source = "./terraform"

  project_id    = "my-gcp-project"
  region        = "us-central1"
  location      = "global"
  data_store_id = "box-chatbot-datastore"
  engine_id     = "box-chatbot-engine"
}

# 출력값 사용
output "chatbot_url" {
  value = module.box_chatbot.website_url
}
```
