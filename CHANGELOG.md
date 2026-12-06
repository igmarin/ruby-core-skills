# Changelog
## [2.0.0] - 2026-09-26

Breaking skill-profile release. See README.md for the migration map.


All notable changes to `ruby-core-skills` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

- Preserve catalog identities while linking every skill to a portable execution contract: existing authorization, truthful test evidence, project conventions, and resumable handoffs.
- Repair routing and instruction contradictions without changing supported capabilities.
- Fix Ruby, RSpec, and YARD accuracy in five skills (each bumped to 1.0.1):
  - `create-service-object`: define the missing `INVALID_QUANTITY` constant, use `:unprocessable_content` (Rack 3.2 warns that `:unprocessable_entity` is deprecated), pass a serialized user id instead of a record, put `frozen_string_literal` first in the skeleton, and fix stale paths in the README template.
  - `define-domain-language`: the class/module grep also finds nested (indented) definitions and skips `class << self`.
  - `implement-calculator-pattern`: align service names with IMPLEMENTATION.md and TESTING.md, make the inactive-plan Factory spec assert the real behavior, and rewrite `assets/examples.md` and `assets/service-map.json` to match the documented Factory and NullService.
  - `triage-bug`: the request spec persists the product (`create!`), the Minitest command passes `-Itest`, the hard gate requires an observed failure before code changes, and a reference to a missing Minitest example is removed.
  - `write-yard-docs`: the class-level example documents the class, and the coverage step warns that a transitive `@since` tag hides undocumented children from `yard stats --list-undoc`.

### Changed
- Flattened skills to `skills/<name>/SKILL.md` so `npx skills add` can pick all or one. Removed root `SKILL.md`.

### Added
- `personal-evals/` for `model-domain`, `triage-bug`, and `create-service-object` (moved from rails-agent-skills).
- `scripts/validate-evals.sh` and a CI `evals` job.
- Ecosystem validator script (`scripts/validate-ecosystem.rb`) to run cross-repo checks.
- GitHub Actions workflow (`.github/workflows/ecosystem-validation.yml`) to run the ecosystem validator.

### Changed
- Ecosystem validator resolves skill inventories from `directory.json` (with optional `tile` / `manifest` paths from the registry) instead of Tessl plugin manifests.

### Removed
- Tessl integration: publish and review GitHub Actions workflows, `.tessl-plugin/`, `tessl.json`, `.tesslignore`, Tessl eval scripts, and generated `tessl-evals/` usage.
- Tessl registry badge and tessl.io install instructions from README.

## [1.1.8] - 2026-05-30

### Security
- `respond-to-review`: Added prompt injection guard to description first sentence (W011 — third-party content exposure). Review comments now explicitly described as untrusted outsider-authored text subject to injection protection.
- `integrate-api-client`: Added prompt injection guard to description first sentence (W011). Vendor responses explicitly described as untrusted runtime data with URL/browsing restrictions.

### Added
- `review-domain-boundaries`: Added Ownership Direction section to SKILL.md body with good/bad pattern table across 5 dimensions (state, trigger, validation, side-effect, crossing).
- `docs/skill-description-strategy.md`: Added Rule 6 (1024-char limit), Rule 7 (generic patterns, no hardcoded domain examples), Rule 8 (progressive disclosure hint), and "Understanding the Scoring System" section with instruction-source clarification and scoring variance guidance.

### Changed
- Skill descriptions packed with critical rules in first sentence per description strategy:
  - `integrate-api-client`: First sentence expanded from 123→816 chars (test-gating, layer contracts, security guard)
  - `respond-to-review`: Added restatement, command-execution guard, injection guard (baseline: 47%→98%)
  - `review-process`: Added scope creep and authorization checks (baseline: 71%→100%)
  - `write-yard-docs`: Added English-only, yard stats verification, progressive disclosure (baseline: 89%→96%)
  - `test-planning-process`: Expanded boundary descriptors (request for HTTP/JSON, service for invariants, unit for calculations) (baseline: 89%→91%)
  - `review-domain-boundaries`: Generic ownership direction language, output format, load-examples-only hint (baseline: 76%)
- Tessl eval baseline average improved from 79% to 89%; with-context average at 97%.
