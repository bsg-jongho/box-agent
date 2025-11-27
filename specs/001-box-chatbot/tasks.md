# Tasks: AWS BOX Program Chatbot Infrastructure

**Input**: Design documents from `/specs/001-box-chatbot/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

**Tests**: Not requested - test tasks are omitted.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- **IaC Project**: `terraform/` at repository root
- Modules: `terraform/modules/{module-name}/`
- Templates: `terraform/templates/`

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Terraform project initialization and base structure

- [x] T001 Create Terraform directory structure: `terraform/`, `terraform/modules/discovery-engine/`, `terraform/modules/static-website/`, `terraform/templates/`
- [x] T002 [P] Create `terraform/versions.tf` with Terraform >= 1.14.0 and google provider version constraints
- [x] T003 [P] Create `terraform/variables.tf` with input variables (project_id, region, location, data_store_id, engine_id, bucket_name) and validations from data-model.md
- [x] T004 [P] Create `terraform/terraform.tfvars.example` with example variable values
- [x] T004b [P] Create `terraform/backend.tf.example` with GCS remote state backend configuration (optional for PoC, required for production per Constitution I)

**Checkpoint**: Base Terraform structure ready

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core module structure that MUST be complete before ANY user story implementation

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [x] T005 [P] Create `terraform/modules/discovery-engine/variables.tf` with module input variables
- [x] T006 [P] Create `terraform/modules/discovery-engine/outputs.tf` with module output definitions (data_store_name, data_store_id, engine_name, engine_id, widget_config_id)
- [x] T007 [P] Create `terraform/modules/static-website/variables.tf` with module input variables
- [x] T008 [P] Create `terraform/modules/static-website/outputs.tf` with module output definitions (bucket_name, bucket_url, website_url, index_object_url)

**Checkpoint**: Module interfaces defined - implementation can begin

---

## Phase 3: User Story 1 - Terraform으로 전체 인프라 프로비저닝 (Priority: P1) 🎯 MVP

**Goal**: `terraform apply` 실행 시 Discovery Engine + Cloud Storage 리소스가 생성되고, 웹사이트 URL이 출력됨

**Independent Test**: `terraform apply` 후 출력된 URL로 접속하여 챗봇 위젯 페이지가 로드되는지 확인

### Implementation for User Story 1

- [x] T009 [US1] Create `terraform/modules/discovery-engine/main.tf` with google_discovery_engine_data_store resource (location=global, content_config=NO_CONTENT, industry_vertical=GENERIC)
- [x] T010 [US1] Add google_discovery_engine_search_engine resource to `terraform/modules/discovery-engine/main.tf` with search_add_ons=["SEARCH_ADD_ON_LLM"]
- [x] T011 [US1] Add widget_config_id local computation in `terraform/modules/discovery-engine/main.tf` using format "${var.project_id}_${var.location}_default_collection_${var.engine_id}"
- [x] T012 [US1] Create `terraform/templates/index.html.tpl` with gen-search-widget code and configid template variable
- [x] T013 [US1] Create `terraform/modules/static-website/main.tf` with google_storage_bucket resource (location=US, uniform_bucket_level_access=true, website block)
- [x] T014 [US1] Add google_storage_bucket_iam_member resource to `terraform/modules/static-website/main.tf` with allUsers read access
- [x] T015 [US1] Add google_storage_bucket_object resource to `terraform/modules/static-website/main.tf` using templatefile() for index.html
- [x] T016 [US1] Create `terraform/main.tf` with provider configuration and module calls (discovery_engine, static_website) with inter-module dependency
- [x] T017 [US1] Create `terraform/outputs.tf` with root module outputs (website_url, data_store_id, engine_id, bucket_name, console_widget_path)
- [x] T018 [US1] Run `terraform init` and `terraform validate` to verify configuration syntax
- [x] T019 [US1] Run `terraform plan` to verify resource creation plan

**Checkpoint**: User Story 1 complete - `terraform apply` should create all resources and output website URL

---

## Phase 4: User Story 2 - Data Store에 Google Drive 연동 (Priority: P2)

**Goal**: 생성된 빈 Data Store가 Google Drive 연동 가능한 상태로 준비됨

**Independent Test**: GCP Console에서 Data Store 확인 시 Google Drive 연결 옵션이 활성화되어 있음

### Implementation for User Story 2

- [x] T020 [US2] Verify data_store content_config=NO_CONTENT in `terraform/modules/discovery-engine/main.tf` allows Google Drive connection
- [x] T021 [US2] Add `# [MANUAL STEP REQUIRED]` comment block to `terraform/outputs.tf` with Google Drive OAuth setup instructions
- [x] T022 [US2] Update `terraform/terraform.tfvars.example` with comment explaining manual Google Drive setup step

**Checkpoint**: User Story 2 complete - Data Store is ready for manual Google Drive connection

---

## Phase 5: User Story 3 - GenAI 기반 검색 응답 활성화 (Priority: P1)

**Goal**: Search App에 SEARCH_ADD_ON_LLM이 활성화되어 LLM 기반 응답 제공 가능

**Independent Test**: GCP Console에서 Search App 설정 확인 시 GenAI features 활성화 상태

### Implementation for User Story 3

- [x] T023 [US3] Verify search_engine_config.search_add_ons contains "SEARCH_ADD_ON_LLM" in `terraform/modules/discovery-engine/main.tf`
- [x] T024 [US3] Add output `genai_enabled` to `terraform/modules/discovery-engine/outputs.tf` as boolean true (documentation purpose)
- [x] T025 [US3] Add console_widget_path output to `terraform/outputs.tf` for easy GCP Console navigation

**Checkpoint**: User Story 3 complete - GenAI feature is enabled in Search App configuration

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [x] T026 [P] Add README.md to `terraform/` with usage instructions and architecture diagram
- [x] T027 [P] Add .gitignore to `terraform/` with terraform state and sensitive files exclusion
- [x] T028 Run quickstart.md validation - execute full `terraform init && terraform plan` workflow
- [x] T029 Final review - verify all outputs match contracts/outputs.md specification

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on T001 completion (directory structure)
- **User Story 1 (Phase 3)**: Depends on Phase 2 completion - BLOCKS other stories
- **User Story 2 (Phase 4)**: Can start after T009-T010 (data store resource defined)
- **User Story 3 (Phase 5)**: Can start after T010 (search engine resource defined)
- **Polish (Phase 6)**: Depends on all user stories being complete

### User Story Dependencies

```
Phase 1 (Setup)
    │
    ▼
Phase 2 (Foundational)
    │
    ├─────────────────────┬─────────────────────┐
    ▼                     ▼                     ▼
Phase 3 (US1)        Phase 4 (US2)        Phase 5 (US3)
[P1 - MVP]           [P2 - Manual]        [P1 - GenAI]
    │                     │                     │
    └─────────────────────┴─────────────────────┘
                          │
                          ▼
                   Phase 6 (Polish)
```

### Within Each User Story

- Resource definitions before outputs
- Module files before root module integration
- Validate after each logical group

### Parallel Opportunities

**Phase 1 (Setup)**:
```
T002, T003, T004 can run in parallel after T001
```

**Phase 2 (Foundational)**:
```
T005, T006, T007, T008 can ALL run in parallel
```

**Phase 3 (User Story 1)**:
```
T009, T010 must be sequential (search_engine depends on data_store)
T012 can run in parallel with T009-T011
T013, T014, T015 must be sequential within static-website module
```

---

## Parallel Example: Phase 2 (Foundational)

```bash
# Launch all module interface files together:
Task: "Create terraform/modules/discovery-engine/variables.tf"
Task: "Create terraform/modules/discovery-engine/outputs.tf"
Task: "Create terraform/modules/static-website/variables.tf"
Task: "Create terraform/modules/static-website/outputs.tf"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup (T001-T004)
2. Complete Phase 2: Foundational (T005-T008)
3. Complete Phase 3: User Story 1 (T009-T019)
4. **STOP and VALIDATE**: `terraform plan` should show all resources
5. Deploy with `terraform apply` if ready

### Incremental Delivery

1. Complete Setup + Foundational → Terraform structure ready
2. Add User Story 1 → Test with `terraform plan` → Deploy (MVP!)
3. Add User Story 2 → Document manual step → Ready for Google Drive
4. Add User Story 3 → Verify GenAI → Full feature complete
5. Each story adds value without breaking previous configuration

### Single Developer Strategy

Recommended execution order for single developer:

1. T001 → T002, T003, T004 (parallel)
2. T005, T006, T007, T008 (parallel)
3. T009 → T010 → T011 (sequential - discovery-engine)
4. T012 (parallel with T013-T015)
5. T013 → T014 → T015 (sequential - static-website)
6. T016 → T017 → T018 → T019 (root module integration)
7. T020 → T021 → T022 (US2 verification)
8. T023 → T024 → T025 (US3 verification)
9. T026, T027 (parallel) → T028 → T029

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- IaC project: "tests" = `terraform validate` + `terraform plan`
- Commit after each phase completion
- Stop at any checkpoint to validate with `terraform plan`
- Avoid: hardcoded values (use variables), missing outputs, unvalidated syntax
