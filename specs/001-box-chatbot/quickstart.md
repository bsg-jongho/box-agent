# Quickstart Guide: AWS BOX Program Chatbot Infrastructure

**Date**: 2025-11-27
**Branch**: `001-box-chatbot`
**Time to Complete**: ~10분

## Prerequisites

### 1. 필수 도구

| Tool | Version | Installation |
|------|---------|--------------|
| Terraform | >= 1.14.0 | [terraform.io](https://www.terraform.io/downloads) |
| gcloud CLI | latest | [cloud.google.com/sdk](https://cloud.google.com/sdk/docs/install) |

### 2. GCP 프로젝트 설정

```bash
# GCP 프로젝트 ID 설정
export PROJECT_ID="your-gcp-project-id"

# gcloud 인증
gcloud auth application-default login

# 프로젝트 설정
gcloud config set project $PROJECT_ID
```

### 3. API 활성화

```bash
# 필수 API 활성화
gcloud services enable discoveryengine.googleapis.com
gcloud services enable storage.googleapis.com
```

### 4. IAM 권한

Terraform 실행자에게 필요한 최소 권한:
- `roles/discoveryengine.admin`
- `roles/storage.admin`

## Quick Deploy

### Step 1: 변수 파일 생성

```bash
cd terraform/

# 예제 파일 복사
cp terraform.tfvars.example terraform.tfvars

# 값 수정
cat > terraform.tfvars << EOF
project_id    = "${PROJECT_ID}"
region        = "us-central1"
location      = "global"
data_store_id = "box-chatbot-datastore"
engine_id     = "box-chatbot-engine"
EOF
```

### Step 2: Terraform 초기화 및 적용

```bash
# 초기화
terraform init

# 계획 확인
terraform plan

# 적용 (약 2-3분 소요)
terraform apply
```

### Step 3: 출력 확인

```bash
# 웹사이트 URL 확인
terraform output website_url

# 모든 출력값 확인
terraform output
```

예상 출력:
```
bucket_name         = "your-project-id-box-chatbot"
console_widget_path = "projects/your-project-id/locations/global/collections/default_collection/engines/box-chatbot-engine"
data_store_id       = "box-chatbot-datastore"
engine_id           = "box-chatbot-engine"
website_url         = "https://storage.googleapis.com/your-project-id-box-chatbot/index.html"
```

## 수동 설정 단계

### [MANUAL STEP REQUIRED] Google Drive 연동

Terraform으로 생성된 빈 Data Store에 Google Drive 데이터 소스를 연결합니다.

1. GCP Console 접속: [Agent Builder > Data Stores](https://console.cloud.google.com/gen-app-builder/data-stores)

2. 생성된 Data Store 선택: `box-chatbot-datastore`

3. "Data sources" 탭 클릭

4. "Add data source" > "Google Drive" 선택

5. OAuth 동의 화면 설정 (최초 1회):
   - User type: Internal (조직 내부용)
   - 필요한 스코프: `https://www.googleapis.com/auth/drive.readonly`

6. Google Drive 폴더/파일 선택

7. 동기화 완료 대기 (데이터 크기에 따라 수분~수시간)

## 검증

### 웹사이트 접속 테스트

```bash
# 브라우저에서 열기
open $(terraform output -raw website_url)

# 또는 curl로 확인
curl -I $(terraform output -raw website_url)
```

예상 응답:
```
HTTP/2 200
content-type: text/html
...
```

### Search App 확인

1. GCP Console: [Agent Builder > Apps](https://console.cloud.google.com/gen-app-builder/apps)
2. `box-chatbot-engine` 앱 확인
3. Settings에서 "GenAI features" 활성화 상태 확인

### 챗봇 기능 테스트

1. 웹사이트 URL 접속
2. 검색 위젯 클릭
3. 테스트 질문 입력 (예: "AWS BOX Program이란?")
4. AI 기반 응답 확인 (Google Drive 연동 완료 후)

## 정리 (Cleanup)

```bash
# 모든 리소스 삭제
terraform destroy

# 확인 후 'yes' 입력
```

**주의**: `force_destroy = true` 설정으로 버킷 내 모든 객체가 함께 삭제됩니다.

## 문제 해결

### 일반적인 오류

| 오류 | 원인 | 해결 |
|------|------|------|
| `API not enabled` | Discovery Engine API 비활성화 | `gcloud services enable discoveryengine.googleapis.com` |
| `Permission denied` | IAM 권한 부족 | `roles/discoveryengine.admin`, `roles/storage.admin` 부여 |
| `Bucket already exists` | 버킷 이름 중복 | `bucket_name` 변수를 고유한 값으로 변경 |
| `Quota exceeded` | API 할당량 초과 | GCP Console에서 할당량 확인 및 요청 |

### 디버깅

```bash
# Terraform 상태 확인
terraform state list

# 특정 리소스 상태 확인
terraform state show module.discovery_engine.google_discovery_engine_data_store.main

# 상세 로그 활성화
TF_LOG=DEBUG terraform apply
```

## 다음 단계

1. **커스텀 도메인 설정**: Cloud CDN + Load Balancer 추가
2. **SSL 인증서**: Google-managed SSL 인증서 적용
3. **모니터링**: Cloud Monitoring 대시보드 구성
4. **로깅**: Cloud Logging으로 검색 쿼리 분석

## 참고 자료

- [Discovery Engine Terraform Docs](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/discovery_engine_data_store)
- [Cloud Storage Static Website](https://cloud.google.com/storage/docs/hosting-static-website)
- [Agent Builder Console](https://console.cloud.google.com/gen-app-builder)
