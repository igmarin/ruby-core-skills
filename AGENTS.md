# Repository guidance

- Do the work the user asked for and list other ideas as follow-ups. Pause only for production data, secrets, deploy, gem push or release, force push, history rewrite, data-deleting migrations, or other irreversible actions, because these can't be undone.
- `directory.json` is the skill registry. Keep each registered path valid.
- This pack owns Ruby language and application patterns; Rails-specific conventions live in `rails-agent-skills`.
- Process (AC, test loop, review, draft PR) lives in `heads-down` and `ship-gate` from `agnostic-planning-skills`. This pack owns `ruby-baseline` (house rules) and on-demand pattern cards; do not add process skills here.
- `create-service-object` owns the one service result contract; other cards point to it instead of defining their own.
- Skill descriptions: one "Use when ..." sentence, 300 characters or fewer. No eval-grader wording or blocking checkpoints in skill bodies.
- Behavior changes are test-first: write a focused test, run it, and confirm it fails for the expected reason before implementing. Reviews, docs, setup, and mechanical changes that do not alter behavior do not need test-first.
- Keep examples and templates opt-in unless a skill needs them on every invocation.
- Run `ruby scripts/validate-ecosystem.rb` after registry or cross-pack changes.

## Ruby code conventions

- Start every Ruby file with `# frozen_string_literal: true`.
- Write YARD docs in English for new or changed public interfaces.
- Follow Standard Ruby or RuboCop default idioms unless the project configures otherwise.
- Write logs, identifiers, comments and user-facing output in English unless asked otherwise.
