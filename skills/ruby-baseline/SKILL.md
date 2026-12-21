---
name: ruby-baseline
license: MIT
description: Use when changing or reviewing plain Ruby code or a gem (a Gemfile or .gemspec without Rails); in a Rails app, rails-baseline replaces this card.
metadata:
  version: 1.0.0
  user-invocable: "true"
---
# Ruby Baseline

House rules for Ruby code. The process (AC, test loop, review, PR) lives in `heads-down` and `ship-gate`. This card only constrains the code.

Repo config beats this card: `.rubocop.yml`, `.standard.yml`, `.yardopts`, `AGENTS.md`, and the style of the nearest neighbor file.

## Before writing

- Read versions from `Gemfile.lock`, the `.gemspec` (`required_ruby_version`, dependency bounds) or `.ruby-version`. Do not use features the floor version lacks (`Data.define` needs 3.2; endless methods need 3.0).
- Find the test command: `bundle exec rspec` when RSpec is in the Gemfile, otherwise `bundle exec rake test` or `ruby -Itest`.
- Read one neighbor file per layer you touch.

## Code

- `# frozen_string_literal: true` first in every Ruby file.
- Standard Ruby or RuboCop defaults unless the repo configures otherwise. Run the linter on changed files only.
- Services follow `create-service-object` and its result contract. Do not add a second result shape.
- English for identifiers, logs, comments and messages.
- Gems: keep the public API in the top-level namespace. Add a CHANGELOG line for user-visible changes when the repo keeps one. Bump `version.rb` only when the task is a release.
- YARD `@param` on a public `initialize` when construction is part of the public API.

## Where the first test goes

Write it at the highest boundary where the behavior or bug is visible.

| Behavior or symptom | First test |
|---------------------|------------|
| Public API of a gem or library | Spec on the public method, as a caller would use it |
| Wrong value, rule or state transition | Unit spec on the object that owns the rule |
| Use case across objects | Service spec on `.call` |
| External integration, parsing, mapping | Client-layer spec with synthetic fixtures (`integrate-api-client`) |
| Background or async side effect | Worker or job spec |
| CLI or executable | Spec that runs the command and checks output and exit status |

If the test fails for the wrong reason (setup error, missing constant), move down one layer. The right boundary is where the failure message names the missing behavior.

## RSpec style

- `describe '.call'` or `describe '#method'`; `subject(:result)` for the call under test.
- Inject collaborators and double the instance with `instance_double`. No class-level stubs like `allow(Client).to receive(:fetch)`.
- `let` by default; `let!` only when the record must exist before the action.
- Example names in present tense, without "should" and without "and".
- Synthetic fixtures only. Never paste real vendor payloads or secrets into specs.

## YARD on changed public APIs

- One-line summary on each public class and module.
- `@param` for each argument, `@option` for hash keys, `@return` with the exact hash shape for results.
- One `@raise` per exception class, only for exceptions that escape to callers.
- Document `self.call` and `#call` separately.
- Check with `yard stats --list-undoc`. A `@since` on a parent makes undocumented children look documented, so read those children.
- Tagged notes (`TODO:`, `FIXME:`, `HACK:`, `NOTE:`, `OPTIMIZE:`) carry an owner, ticket or next step.

Advanced tags and tagged-note examples: `references/yard.md`.

## On-demand cards

- `create-service-object`: service classes, the result contract, variant calculators.
- `integrate-api-client`: external HTTP APIs in layers.
- `model-domain`: domain modeling, shared terms, boundary review.
