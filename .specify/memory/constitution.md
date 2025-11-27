<!--
=== Sync Impact Report ===
Version change: 0.0.0 → 1.0.0 (Initial ratification)
Note: Terraform >= 1.14.0, google provider as default (google-beta only for preview features)
Modified principles: N/A (new constitution)
Added sections:
  - Core Principles (5 principles)
  - Technology Stack section
  - Interaction Rules section
  - Governance section
Removed sections: N/A
Templates requiring updates:
  - .specify/templates/plan-template.md: ✅ Compatible (Constitution Check section exists)
  - .specify/templates/spec-template.md: ✅ Compatible (no constitution-specific references)
  - .specify/templates/tasks-template.md: ✅ Compatible (no constitution-specific references)
Follow-up TODOs: None
========================
-->

# box-agent Constitution

## Core Principles

### I. Infrastructure as Code Best Practices

All infrastructure MUST follow IaC principles: modularity, idempotency, and security.

- Every Terraform configuration MUST be modular and reusable
- Resources MUST be idempotent - applying the same configuration twice produces identical results
- Security MUST be considered at every layer (IAM, networking, encryption)
- State MUST be managed remotely with appropriate locking mechanisms

**Rationale**: IaC ensures reproducibility, auditability, and reduces configuration drift across environments.

### II. Provider Standards

The `google` provider MUST be used by default, with `google-beta` only for preview features.

- Terraform version MUST be >= 1.14.0
- Use `google_discovery_engine_*` resources for Agent Builder
- Pin provider versions explicitly (both `google` and `google-beta` at same version)
- Use `google-beta` only when specific beta features are required
- Document beta usage with `# [BETA]` comments explaining why beta is needed

**Rationale**: Most Discovery Engine features are now GA. Using `google` by default ensures stability while allowing beta access when necessary.

### III. Security and Variable Management

Sensitive values MUST NEVER be hardcoded in Terraform configurations.

- Project IDs, secrets, and sensitive names MUST use `variables.tf`
- Use `sensitive = true` for variables containing secrets
- Leverage Secret Manager for runtime secrets where applicable
- All variable files MUST include descriptions and validation rules

**Rationale**: Hardcoded secrets create security vulnerabilities and make configurations non-portable.

### IV. Manual Step Handling

Steps that cannot be automated via Terraform MUST be clearly documented.

- Mark manual steps with `# [MANUAL STEP REQUIRED]` comments in code
- Google Drive OAuth 2.0 consent screens MUST be documented as manual
- Include step-by-step instructions for any manual configuration
- Reference manual steps in module README files

**Rationale**: Some GCP operations require console access or OAuth flows that Terraform cannot automate.

### V. Output Requirements

Terraform configurations MUST provide outputs for integration purposes.

- Always output Resource IDs needed for downstream integration
- Include Widget IDs, App IDs, and endpoint URLs in outputs
- Use descriptive output names and include descriptions
- Format outputs for easy consumption by other modules or scripts

**Rationale**: Outputs enable module composition and integration with external systems.

## Technology Stack

**Provider**: `google` (default), `google-beta` (for preview features only)
**Terraform Version**: >= 1.14.0
**Key Resources**: `google_discovery_engine_*` for Agent Builder
**State Management**: Remote backend with locking (GCS recommended)

## Interaction Rules

**Directness**: When code is requested, provide it immediately without conversational filler.

**Completeness**: All Terraform code MUST be self-contained and runnable, including:
- Provider configuration
- Resource definitions
- Variable declarations
- Output definitions

**Minimalism**: Comments MUST focus on "Why", not "What". Do not explain standard Terraform functionality.

## Governance

This constitution supersedes all other development practices for this project.

**Amendment Process**:
1. Proposed changes MUST be documented with rationale
2. Changes require review and approval before implementation
3. All amendments MUST include a migration plan for existing code
4. Version number MUST be incremented per semantic versioning rules

**Compliance**:
- All PRs MUST verify compliance with these principles
- Complexity beyond these principles MUST be justified in writing
- Regular audits SHOULD verify adherence to security principles

**Version**: 1.0.0 | **Ratified**: 2025-11-27 | **Last Amended**: 2025-11-27
