# Data Model: AWS BOX Program Chatbot Infrastructure

**Date**: 2025-11-27
**Branch**: `001-box-chatbot`

## Overview

이 문서는 Terraform으로 관리되는 GCP 리소스의 데이터 모델을 정의합니다.

## Terraform Resources

### 1. Discovery Engine Data Store

**Resource**: `google_discovery_engine_data_store`

| Attribute | Type | Required | Description |
|-----------|------|----------|-------------|
| location | string | Yes | 리소스 위치 ("global", "us", "eu") |
| data_store_id | string | Yes | Data Store 고유 ID |
| display_name | string | Yes | 표시 이름 (UTF-8, 128자 제한) |
| industry_vertical | string | Yes | 산업 분야 ("GENERIC") |
| content_config | string | Yes | 콘텐츠 설정 ("NO_CONTENT") |
| solution_types | list(string) | No | 솔루션 유형 (["SOLUTION_TYPE_SEARCH"]) |

**Outputs**:
- `name`: 전체 리소스 경로
- `data_store_id`: Data Store ID
- `default_schema_id`: 기본 스키마 ID

### 2. Discovery Engine Search Engine

**Resource**: `google_discovery_engine_search_engine`

| Attribute | Type | Required | Description |
|-----------|------|----------|-------------|
| engine_id | string | Yes | Search Engine 고유 ID |
| collection_id | string | Yes | 컬렉션 ID ("default_collection") |
| location | string | Yes | 리소스 위치 |
| display_name | string | Yes | 표시 이름 |
| data_store_ids | list(string) | Yes | 연결된 Data Store ID 목록 |
| search_engine_config | object | Yes | 검색 엔진 설정 |

**search_engine_config**:
| Attribute | Type | Default | Description |
|-----------|------|---------|-------------|
| search_tier | string | "SEARCH_TIER_STANDARD" | 검색 티어 |
| search_add_ons | list(string) | [] | 추가 기능 (["SEARCH_ADD_ON_LLM"]) |

**Outputs**:
- `name`: 전체 리소스 경로
- `engine_id`: Search Engine ID

### 3. Cloud Storage Bucket

**Resource**: `google_storage_bucket`

| Attribute | Type | Required | Description |
|-----------|------|----------|-------------|
| name | string | Yes | 버킷 이름 (전역 고유) |
| location | string | Yes | 버킷 위치 ("US") |
| force_destroy | bool | No | 삭제 시 객체 포함 삭제 |
| uniform_bucket_level_access | bool | No | IAM 기반 접근 제어 |
| website | object | No | 정적 웹사이트 설정 |

**website**:
| Attribute | Type | Description |
|-----------|------|-------------|
| main_page_suffix | string | 메인 페이지 파일명 ("index.html") |
| not_found_page | string | 404 에러 페이지 ("404.html") |

**Outputs**:
- `name`: 버킷 이름
- `url`: 버킷 URL (gs://...)
- `self_link`: 버킷 self link

### 4. Cloud Storage Bucket IAM

**Resource**: `google_storage_bucket_iam_member`

| Attribute | Type | Required | Description |
|-----------|------|----------|-------------|
| bucket | string | Yes | 대상 버킷 이름 |
| role | string | Yes | IAM 역할 |
| member | string | Yes | 권한 부여 대상 |

### 5. Cloud Storage Bucket Object

**Resource**: `google_storage_bucket_object`

| Attribute | Type | Required | Description |
|-----------|------|----------|-------------|
| name | string | Yes | 객체 이름 (파일 경로) |
| bucket | string | Yes | 대상 버킷 이름 |
| content | string | One of | 객체 내용 (문자열) |
| source | string | One of | 로컬 파일 경로 |
| content_type | string | No | MIME 타입 |

**Outputs**:
- `self_link`: 객체 self link
- `media_link`: 다운로드 URL

## Terraform Variables

### Input Variables

| Variable | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| project_id | string | Yes | - | GCP 프로젝트 ID |
| region | string | No | "us-central1" | GCP 리전 |
| location | string | No | "global" | Discovery Engine 위치 |
| data_store_id | string | No | "box-chatbot-datastore" | Data Store ID |
| engine_id | string | No | "box-chatbot-engine" | Search Engine ID |
| bucket_name | string | No | - | 버킷 이름 (기본: {project_id}-box-chatbot) |

### Output Variables

| Output | Type | Description |
|--------|------|-------------|
| website_url | string | 정적 웹사이트 URL |
| data_store_id | string | 생성된 Data Store ID |
| engine_id | string | 생성된 Search Engine ID |
| bucket_name | string | 생성된 버킷 이름 |
| console_widget_path | string | GCP Console 위젯 경로 |

## Resource Dependencies

```
┌─────────────────────────────────┐
│ google_discovery_engine_        │
│ data_store                      │
└────────────────┬────────────────┘
                 │
                 ▼
┌─────────────────────────────────┐
│ google_discovery_engine_        │
│ search_engine                   │
└────────────────┬────────────────┘
                 │
                 ▼
┌─────────────────────────────────┐
│ google_storage_bucket           │
└────────────────┬────────────────┘
                 │
        ┌────────┴────────┐
        ▼                 ▼
┌───────────────┐ ┌───────────────┐
│ bucket_iam_   │ │ bucket_object │
│ member        │ │ (index.html)  │
└───────────────┘ └───────────────┘
```

## Validation Rules

### Variable Validations

```hcl
variable "project_id" {
  type        = string
  description = "GCP Project ID"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be 6-30 characters, lowercase letters, digits, and hyphens."
  }
}

variable "data_store_id" {
  type        = string
  description = "Discovery Engine Data Store ID"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]*[a-z0-9]$", var.data_store_id))
    error_message = "Data Store ID must start with a letter and contain only lowercase letters, digits, and hyphens."
  }
}

variable "engine_id" {
  type        = string
  description = "Discovery Engine Search Engine ID"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]*[a-z0-9]$", var.engine_id))
    error_message = "Engine ID must start with a letter and contain only lowercase letters, digits, and hyphens."
  }
}
```

## State Transitions

### Data Store Lifecycle

1. **Created**: Terraform apply로 생성
2. **Empty**: 초기 상태 (NO_CONTENT)
3. **Configured**: [MANUAL] Google Drive 연동 설정
4. **Synced**: [MANUAL] 데이터 동기화 완료
5. **Destroyed**: Terraform destroy로 삭제

### Search Engine Lifecycle

1. **Created**: Data Store 연결과 함께 생성
2. **Active**: GenAI 기능 활성화 상태
3. **Destroyed**: Terraform destroy로 삭제
