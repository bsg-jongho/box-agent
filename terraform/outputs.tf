output "website_url" {
  description = "Chatbot website URL"
  value       = module.static_website.website_url
}

output "data_store_id" {
  description = "Discovery Engine Data Store ID"
  value       = module.discovery_engine.data_store_id
}

output "engine_id" {
  description = "Discovery Engine Search Engine ID"
  value       = module.discovery_engine.engine_id
}

output "bucket_name" {
  description = "Cloud Storage bucket name"
  value       = module.static_website.bucket_name
}

output "console_widget_path" {
  description = "GCP Console path for widget configuration"
  value       = "projects/${var.project_id}/locations/${var.location}/collections/default_collection/engines/${module.discovery_engine.engine_id}"
}

# =============================================================================
# [MANUAL STEP REQUIRED] Google Drive 연동
# =============================================================================
# Terraform으로 생성된 Data Store는 빈 상태(NO_CONTENT)입니다.
# 챗봇이 실제 데이터를 검색하려면 Google Drive를 수동으로 연결해야 합니다.
#
# 설정 방법:
# 1. GCP Console 접속: https://console.cloud.google.com/gen-app-builder/data-stores
# 2. 생성된 Data Store 선택: box-chatbot-datastore
# 3. "Data sources" 탭 > "Add data source" > "Google Drive" 선택
# 4. OAuth 동의 화면 설정 (최초 1회)
# 5. 연동할 Google Drive 폴더/파일 선택
# 6. 동기화 완료 대기
# =============================================================================
