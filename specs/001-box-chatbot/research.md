# Research: AWS BOX Program Chatbot Infrastructure

**Date**: 2025-11-27
**Branch**: `001-box-chatbot`

## Executive Summary

GCP Discovery Engine과 Cloud Storage를 사용한 챗봇 인프라를 Terraform으로 구축하기 위한 기술 조사 결과입니다.

## 1. Discovery Engine Terraform Resources

### 1.1 google_discovery_engine_data_store

**Decision**: `google_discovery_engine_data_store` 리소스를 사용하여 Data Store 생성

**Key Configuration**:
```hcl
resource "google_discovery_engine_data_store" "main" {
  location          = "global"
  data_store_id     = "box-chatbot-datastore"
  display_name      = "BOX Program Data Store"
  industry_vertical = "GENERIC"
  content_config    = "NO_CONTENT"  # Google Drive 연동 시 빈 상태로 생성
  solution_types    = ["SOLUTION_TYPE_SEARCH"]
}
```

**Rationale**:
- `content_config = "NO_CONTENT"`: Google Drive 연동을 위해 빈 Data Store로 생성
- `solution_types = ["SOLUTION_TYPE_SEARCH"]`: Search 기능 활성화
- `location = "global"`: 전역 엔드포인트 사용으로 레이턴시 최적화

**Alternatives Considered**:
- `content_config = "CONTENT_REQUIRED"`: 초기 콘텐츠 필요 - Google Drive 수동 연동에 부적합
- `content_config = "PUBLIC_WEBSITE"`: 웹사이트 크롤링용 - 요구사항과 불일치

### 1.2 google_discovery_engine_search_engine

**Decision**: `google_discovery_engine_search_engine` 리소스로 Search App 생성, `search_add_ons = ["SEARCH_ADD_ON_LLM"]`으로 GenAI 활성화

**Key Configuration**:
```hcl
resource "google_discovery_engine_search_engine" "main" {
  engine_id     = "box-chatbot-engine"
  collection_id = "default_collection"
  location      = google_discovery_engine_data_store.main.location
  display_name  = "BOX Program Chatbot"
  data_store_ids = [google_discovery_engine_data_store.main.data_store_id]

  search_engine_config {
    search_tier    = "SEARCH_TIER_STANDARD"
    search_add_ons = ["SEARCH_ADD_ON_LLM"]  # GenAI 활성화
  }
}
```

**Rationale**:
- `search_add_ons = ["SEARCH_ADD_ON_LLM"]`: LLM 기반 답변 생성 활성화 (요구사항 FR-003)
- `search_tier = "SEARCH_TIER_STANDARD"`: 기본 티어로 충분

**Alternatives Considered**:
- `SEARCH_TIER_ENTERPRISE`: 고급 기능 필요 없음, 비용 증가
- GenAI 없는 검색: 단순 검색 결과만 반환 - 요구사항 불충족

### 1.3 Provider 선택

**Decision**: `google` provider 사용 (버전 7.12.0)

**Rationale**:
- Discovery Engine 리소스가 GA provider에서 지원됨
- `google-beta` 불필요 - 헌법 원칙 II 준수

## 2. Cloud Storage Static Website Hosting

### 2.1 google_storage_bucket

**Decision**: 정적 웹 호스팅용 GCS 버킷 생성, `website` 블록 설정

**Key Configuration**:
```hcl
resource "google_storage_bucket" "website" {
  name          = "${var.project_id}-box-chatbot-website"
  location      = "US"  # 무료 티어 리전
  force_destroy = true

  uniform_bucket_level_access = true

  website {
    main_page_suffix = "index.html"
    not_found_page   = "404.html"
  }
}
```

**Rationale**:
- `uniform_bucket_level_access = true`: IAM 기반 권한 관리 (보안 모범 사례)
- `location = "US"`: 무료 티어 활용 (us-east1, us-west1, us-central1)
- `website` 블록: 정적 웹사이트 호스팅 활성화

### 2.2 Public Access Configuration

**Decision**: IAM 정책으로 공개 읽기 권한 부여

**Key Configuration**:
```hcl
resource "google_storage_bucket_iam_member" "public_read" {
  bucket = google_storage_bucket.website.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}
```

**Rationale**:
- `allUsers`: 공개 웹사이트에 필요한 익명 접근 허용
- `roles/storage.objectViewer`: 읽기 전용 권한 (최소 권한 원칙)

### 2.3 google_storage_bucket_object

**Decision**: `content` 속성으로 index.html 인라인 생성 또는 `templatefile()` 사용

**Key Configuration**:
```hcl
resource "google_storage_bucket_object" "index" {
  name         = "index.html"
  bucket       = google_storage_bucket.website.name
  content_type = "text/html"
  content      = templatefile("${path.module}/templates/index.html.tpl", {
    project_id    = var.project_id
    location      = var.location
    collection_id = "default_collection"
    engine_id     = google_discovery_engine_search_engine.main.engine_id
  })
}
```

**Rationale**:
- `templatefile()`: 위젯 코드에 동적으로 리소스 ID 삽입
- `content` 속성: 파일 업로드 없이 Terraform에서 직접 생성

## 3. Widget Integration

### 3.1 Widget Code Structure

**Decision**: Google 제공 Search Widget JavaScript 사용

**Key Configuration** (index.html.tpl):
```html
<!DOCTYPE html>
<html>
<head>
  <title>AWS BOX Program Chatbot</title>
  <link rel="stylesheet" href="https://cloud.google.com/ai/gen-app-builder/client/css/v1/widget.css">
</head>
<body>
  <gen-search-widget
    configid="${project_id}_${location}_${collection_id}_${engine_id}"
    triggertitle="Search">
  </gen-search-widget>
  <script src="https://cloud.google.com/ai/gen-app-builder/client/js/v1/widget.js"></script>
</body>
</html>
```

**Rationale**:
- Google 공식 위젯 사용으로 유지보수 부담 최소화
- `configid` 동적 생성으로 Terraform 자동화 가능

## 4. Network Tier Selection

**Decision**: Standard Network Tier 사용 불가 - Cloud Storage는 기본적으로 Premium Tier

**Findings**:
- Cloud Storage 버킷은 Network Tier 선택 옵션 없음
- Egress 요금은 Premium Tier 기준 적용
- 단, 무료 티어로 월 1GB egress 제공

**Rationale**:
- 소규모 PoC에서 1GB 무료 egress로 충분
- 대용량 트래픽 시 Cloud CDN 추가 고려

## 5. Terraform State Management

**Decision**: GCS backend 사용 권장 (헌법 원칙 I)

**Key Configuration**:
```hcl
terraform {
  backend "gcs" {
    bucket = "terraform-state-bucket"
    prefix = "box-chatbot"
  }
}
```

**Rationale**:
- 원격 상태 저장으로 팀 협업 가능
- 상태 잠금으로 동시 실행 방지

**Alternatives Considered**:
- Local backend: 단일 사용자에게만 적합, 팀 협업 불가
- S3 backend: AWS 의존성 발생, GCP 프로젝트에 부적합

## 6. Required APIs

다음 API가 GCP 프로젝트에 활성화되어 있어야 함:

1. `discoveryengine.googleapis.com` - Discovery Engine API
2. `storage.googleapis.com` - Cloud Storage API

## 7. IAM Permissions

Terraform 실행자에게 필요한 최소 권한:

- `roles/discoveryengine.admin` - Discovery Engine 리소스 관리
- `roles/storage.admin` - Cloud Storage 버킷 및 객체 관리

## Summary of Decisions

| 항목 | 결정 | 근거 |
|------|------|------|
| Provider | google 7.12.0 | GA 리소스 지원, beta 불필요 |
| Data Store | NO_CONTENT | Google Drive 수동 연동 |
| Search Engine | SEARCH_ADD_ON_LLM | GenAI 답변 필수 |
| Storage Location | US | 무료 티어 활용 |
| Bucket Access | uniform_bucket_level_access | IAM 기반 보안 |
| Widget | gen-search-widget | 공식 위젯, 자동화 가능 |
| State Backend | GCS | 원격 상태 관리 |
