# Repository guidance

- Continue only authorized work; obtain authorization before starting new work that requires it.
- `directory.json` is the skill registry. Keep each registered path valid.
- This pack owns Ruby language and application patterns; Rails-specific conventions live in `rails-agent-skills`.
- `code-workflow` is the sole Ruby process skill; keep its modes short and behavior-specific.
- Keep examples and templates opt-in unless a skill needs them on every invocation.
- Run `ruby scripts/validate-ecosystem.rb` after registry or cross-pack changes.

## Ruby code conventions

- Start every Ruby file with `# frozen_string_literal: true`.
- Write YARD docs in English for new or changed public interfaces.
- Follow Standard Ruby or RuboCop default idioms unless the project configures otherwise.
- Write logs, identifiers, comments and user-facing output in English unless asked otherwise.
