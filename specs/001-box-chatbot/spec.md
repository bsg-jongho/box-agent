# Feature Specification: AWS BOX Program Chatbot Infrastructure

**Feature Branch**: `001-box-chatbot`
**Created**: 2025-11-27
**Status**: Draft
**Input**: User description: "GCP Vertex AI Agent Builder를 활용해 AWS BOX Program 챗봇 인프라 구축 (백엔드 + 프론트엔드 정적 호스팅)"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Terraform으로 전체 인프라 프로비저닝 (Priority: P1)

인프라 관리자가 Terraform 코드를 실행하여 GCP에 Discovery Engine 기반의 Search App, Data Store, 그리고 Cloud Storage 정적 웹 호스팅을 한 번에 생성한다. 코드 실행 완료 후 챗봇 웹페이지 URL이 출력된다.

**Why this priority**: 전체 인프라를 Terraform으로 자동화하여 일관된 배포와 재현성을 보장한다.

**Independent Test**: `terraform apply` 실행 후 출력된 URL로 접속하여 챗봇 위젯이 정상 동작하는지 확인한다.

**Acceptance Scenarios**:

1. **Given** Terraform 코드와 유효한 GCP 인증 정보가 있을 때, **When** `terraform apply`를 실행하면, **Then** Discovery Engine Search App, Data Store, Cloud Storage 버킷이 생성된다.
2. **Given** Terraform apply가 성공적으로 완료되었을 때, **When** Output의 website_url로 접속하면, **Then** 챗봇 위젯이 포함된 웹페이지가 표시된다.
3. **Given** 웹페이지가 로드되었을 때, **When** 챗봇에 질문을 입력하면, **Then** AI 기반 응답이 반환된다 (데이터 연동 후).

---

### User Story 2 - Data Store에 Google Drive 연동 (Priority: P2)

관리자가 생성된 빈 Data Store를 확인하고, GCP Console에서 수동으로 Google Drive 데이터 소스를 연결한다.

**Why this priority**: Data Store 생성은 Terraform으로 자동화되지만, Google Drive OAuth 연동은 수동으로 진행해야 한다.

**Independent Test**: GCP Console에서 생성된 Data Store를 확인하고, Google Drive 연결 옵션이 활성화되어 있는지 확인한다.

**Acceptance Scenarios**:

1. **Given** Terraform으로 Data Store가 생성되었을 때, **When** GCP Console의 Agent Builder > Data Stores로 이동하면, **Then** 생성된 Data Store가 목록에 표시된다.
2. **Given** Data Store가 존재할 때, **When** Data Source 추가를 시도하면, **Then** Google Drive 연결 옵션을 선택할 수 있다.

---

### User Story 3 - GenAI 기반 검색 응답 활성화 (Priority: P1)

Search App에 SEARCH_ADD_ON_LLM이 활성화되어, 사용자 질문에 대해 LLM 기반의 요약/답변이 제공된다.

**Why this priority**: GenAI 기능이 활성화되어야 챗봇이 단순 검색 결과가 아닌 AI 기반 응답을 제공할 수 있다.

**Independent Test**: Search App 생성 후 GCP Console에서 GenAI 설정이 활성화되어 있는지 확인한다.

**Acceptance Scenarios**:

1. **Given** Search App이 생성되었을 때, **When** GCP Console에서 App 설정을 확인하면, **Then** SEARCH_ADD_ON_LLM feature가 활성화되어 있다.

---

### Edge Cases

- Terraform apply 중 GCP API 할당량 초과 시 명확한 에러 메시지가 표시되어야 한다.
- 이미 동일한 이름의 리소스가 존재할 경우 Terraform이 적절히 처리해야 한다.
- GCP 프로젝트에 Discovery Engine API가 활성화되지 않은 경우 안내 메시지가 필요하다.
- Cloud Storage 버킷 이름이 전역적으로 중복될 경우 적절한 에러 메시지가 표시되어야 한다.

## Requirements *(mandatory)*

### Functional Requirements

**백엔드 (Discovery Engine)**:
- **FR-001**: Terraform 코드는 GCP Discovery Engine Search App을 생성해야 한다.
- **FR-002**: Terraform 코드는 Google Drive 연동을 위한 빈 Data Store를 생성해야 한다.
- **FR-003**: Search App에는 SEARCH_ADD_ON_LLM 기능이 활성화되어야 한다.
- **FR-004**: Data Store는 Google Drive 연동 가능한 타입으로 생성되어야 한다.

**프론트엔드 (Cloud Storage 정적 호스팅)**:
- **FR-005**: Terraform 코드는 정적 웹 호스팅용 Cloud Storage 버킷을 생성해야 한다.
- **FR-006**: 버킷은 공개 읽기 권한으로 설정되어야 한다.
- **FR-007**: index.html 파일에 Search App 위젯 코드가 포함되어야 한다.
- **FR-008**: Cloud Storage 무료 티어(5GB 저장, 1GB egress/월)를 활용한다. *(참고: Cloud Storage는 Premium Network Tier 고정이며, Network Tier 선택 불가)*

**공통**:
- **FR-009**: 프로젝트 ID, 리전, 버킷 이름 등 설정값은 변수로 관리되어야 한다.
- **FR-010**: Terraform Output으로 웹사이트 URL을 제공해야 한다.
- **FR-011**: Terraform Output으로 생성된 리소스 ID(App ID, Data Store ID, Bucket Name)를 제공해야 한다.

### Key Entities

- **Search App**: Discovery Engine 기반의 검색 애플리케이션. GenAI 기능 활성화 여부, 연결된 Data Store 정보를 포함한다.
- **Data Store**: 검색 데이터를 저장하는 컨테이너. Google Drive 연동을 위해 빈 상태로 생성되며, 후속 수동 설정이 필요하다.
- **Static Website Bucket**: Cloud Storage 버킷. 챗봇 위젯이 포함된 index.html을 호스팅한다.
- **Widget**: Search App과 연동된 UI 컴포넌트. index.html에 삽입되어 사용자 인터페이스를 제공한다.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: `terraform apply` 실행 후 3분 이내에 모든 리소스가 생성 완료된다.
- **SC-002**: Terraform Output에 접근 가능한 웹사이트 URL이 표시된다.
- **SC-003**: 출력된 URL로 접속 시 챗봇 위젯이 포함된 페이지가 로드된다.
- **SC-004**: 생성된 Search App에서 SEARCH_ADD_ON_LLM이 활성화된 상태로 확인된다.
- **SC-005**: 무료 티어 범위 내에서 운영 가능하다 (Storage 5GB, Network 200GB/월).

## Assumptions

- GCP 프로젝트가 이미 존재하고, 필요한 API가 활성화되어 있다고 가정한다.
- Terraform 실행자에게 적절한 IAM 권한이 부여되어 있다고 가정한다.
- Google Drive OAuth 연동은 Terraform 범위 밖이며, 수동으로 진행된다.
- 커스텀 도메인 및 SSL 인증서는 초기 범위에 포함하지 않는다.

## Out of Scope

- Google Drive OAuth 2.0 consent 설정 (수동 작업)
- 실제 데이터 인덱싱 (수동 작업)
- 커스텀 도메인 연결 및 SSL 인증서 설정
- UI 디자인 커스터마이징 (기본 위젯 사용)
- 대화 히스토리 영구 저장 (세션 내 멀티턴만 지원)

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    Terraform Managed                        │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────────┐      ┌─────────────────────────────┐  │
│  │ Cloud Storage   │      │ Discovery Engine            │  │
│  │ (Static Host)   │      │                             │  │
│  │                 │      │  ┌───────────┐              │  │
│  │  index.html     │─────▶│  │ Search App│              │  │
│  │  (Widget Code)  │      │  │ + GenAI   │              │  │
│  │                 │      │  └─────┬─────┘              │  │
│  └─────────────────┘      │        │                    │  │
│         │                 │  ┌─────▼─────┐              │  │
│         │                 │  │ Data Store│              │  │
│         ▼                 │  │  (Empty)  │              │  │
│  ┌─────────────────┐      │  └───────────┘              │  │
│  │ Website URL     │      │                             │  │
│  │ (Output)        │      └─────────────────────────────┘  │
│  └─────────────────┘                                       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼ [MANUAL STEP REQUIRED]
                    ┌─────────────────┐
                    │ Google Drive    │
                    │ OAuth 연동      │
                    └─────────────────┘
```

## Free Tier Utilization

| 리소스 | 무료 한도 | 예상 사용량 |
|--------|----------|------------|
| Cloud Storage | 5GB/월 (us-east1, us-west1, us-central1) | < 1MB |
| Network Egress | 1GB/월 (무료 티어, Premium Tier 고정) | 트래픽 의존 |
| Discovery Engine Search | 10,000 쿼리/월 | PoC 수준 충분 |
| GenAI (SEARCH_ADD_ON_LLM) | 유료 ($300 크레딧 사용) | 쿼리당 과금 |
