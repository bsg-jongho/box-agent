# Implementation Plan: AWS BOX Program Chatbot Infrastructure

**Branch**: `001-box-chatbot` | **Date**: 2025-11-27 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-box-chatbot/spec.md`

## Summary

Terraform으로 GCP에 AWS BOX Program 챗봇 인프라를 구축한다:
- **백엔드**: Discovery Engine Search App + Data Store (GenAI 활성화)
- **프론트엔드**: Cloud Storage 정적 웹 호스팅 (위젯 포함 index.html)
- **출력**: 웹사이트 URL, 리소스 ID

## Technical Context

**Language/Version**: HCL (Terraform >= 1.14.0)
**Primary Dependencies**: google provider, google-beta provider (if needed for preview features)
**Storage**: GCS (Terraform state), Cloud Storage (static website)
**Testing**: terraform validate, terraform plan
**Target Platform**: GCP (us-central1 recommended for free tier)
**Project Type**: Infrastructure as Code (single Terraform module)
**Performance Goals**: terraform apply < 3분
**Constraints**: 무료 티어 내 운영 (Storage 5GB, Network 200GB/월)
**Scale/Scope**: PoC 수준 (10,000 쿼리/월)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| **I. IaC Best Practices** | ✅ PASS | 모듈화된 Terraform 구성, 멱등성 보장 |
| **II. Provider Standards** | ✅ PASS | google provider 기본, Terraform >= 1.14.0, 버전 고정 |
| **III. Security & Variables** | ✅ PASS | project_id, region 등 변수화, 하드코딩 없음 |
| **IV. Manual Step Handling** | ✅ PASS | Google Drive OAuth는 `# [MANUAL STEP REQUIRED]`로 문서화 |
| **V. Output Requirements** | ✅ PASS | website_url, app_id, data_store_id, bucket_name 출력 |

**Gate Result**: PASS - Phase 0 진행 가능

## Project Structure

### Documentation (this feature)

```text
specs/001-box-chatbot/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output (N/A for IaC - Terraform outputs instead)
└── tasks.md             # Phase 2 output (/speckit.tasks command)
```

### Source Code (repository root)

```text
terraform/
├── main.tf              # Provider configuration, module calls
├── variables.tf         # Input variables with descriptions and validation
├── outputs.tf           # Output definitions
├── versions.tf          # Terraform and provider version constraints
├── terraform.tfvars.example  # Example variable values
│
├── modules/
│   ├── discovery-engine/
│   │   ├── main.tf      # Search App + Data Store resources
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── static-website/
│       ├── main.tf      # Cloud Storage bucket + index.html
│       ├── variables.tf
│       └── outputs.tf
│
└── templates/
    └── index.html.tpl   # Widget code template
```

**Structure Decision**: Infrastructure as Code 프로젝트로, 단일 Terraform 루트 모듈에 두 개의 하위 모듈(discovery-engine, static-website)로 구성. 모듈화를 통해 재사용성과 테스트 용이성 확보.

## Complexity Tracking

> **No violations - Constitution Check passed**

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| N/A | N/A | N/A |
