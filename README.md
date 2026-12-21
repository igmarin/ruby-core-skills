# Ruby Core Skills

Four agent skills for Ruby developers who use a coding agent (Claude Code, Codex, Cursor and others): house rules for plain Ruby and gems, plus on-demand cards for service objects, external API clients and domain modeling.

Install them with the `ruby-rails` profile from [agnostic-planning-skills](https://github.com/igmarin/agnostic-planning-skills#install), which also installs the planning and Rails packs:

```sh
git clone https://github.com/igmarin/agnostic-planning-skills.git
cd agnostic-planning-skills
bash scripts/setup-profile.sh ruby-rails
```

Each skill is a Markdown file under `skills/`. The agent reads each skill's one-sentence description and loads the full file only when your request matches it. Nothing in this pack depends on Rails.

## Where this pack fits

| Pack | Role |
|---|---|
| [agnostic-planning-skills](https://github.com/igmarin/agnostic-planning-skills) | The workflow: `intake` writes acceptance criteria, `heads-down` builds them test-first, `ship-gate` runs checks and review and opens a draft PR. This pack depends on it. |
| ruby-core-skills (this repo) | `ruby-baseline` and three Ruby pattern cards. |
| [rails-agent-skills](https://github.com/igmarin/rails-agent-skills) | `rails-baseline` and Rails cards (migrations, security, jobs, engines and more). Depends on this pack. |

The `ruby-rails` and `ruby-rails-rust` profiles in [profiles.json](https://github.com/igmarin/agnostic-planning-skills/blob/main/profiles.json) install this pack. The workflow itself is documented in the [agnostic-planning-skills README](https://github.com/igmarin/agnostic-planning-skills#workflow).

## Install

The setup script above clones or updates the sibling repos next to `agnostic-planning-skills` and installs the profile into `~/.agents/skills`. Claude Code reads `~/.claude/skills`, so Claude Code users also run `bash scripts/link-claude-skills.sh` from the same checkout.

Without cloning, install the planning pack and this pack with `npx skills`:

```sh
npx skills add igmarin/agnostic-planning-skills -g --skill '*' -a claude-code codex -y
npx skills add igmarin/ruby-core-skills -g --skill '*' -a claude-code codex -y
```

Replace `'*'` with a skill name to install one skill. Updating, agent IDs, second computers and project-level installs are covered in the [profile setup guide](https://github.com/igmarin/agnostic-planning-skills/blob/main/docs/profile-migration.md).

## Which skill loads

A Ruby change loads at most one baseline, alongside `heads-down` and `ship-gate`. The nearest `Gemfile` or `.gemspec` decides which one, so a plain gem vendored inside a Rails repo still gets `ruby-baseline`. Pattern cards load on top of either baseline when the task matches them.

```mermaid
flowchart TD
  start["Agent writes, tests or reviews a Ruby file"] --> rails{"Nearest Gemfile or gemspec depends on rails or railties?"}
  rails -->|"yes"| rb["rails-baseline (rails-agent-skills)"]
  rails -->|"no"| dsl{"Tool DSL file such as Fastfile or Podfile?"}
  dsl -->|"yes"| none["ruby-baseline rules do not apply: make only the asked change"]
  dsl -->|"no"| ruby["ruby-baseline"]
  rb --> card{"Task matches a pattern card?"}
  ruby --> card
  card -->|"service class with .call"| cso["create-service-object"]
  card -->|"external HTTP API"| iac["integrate-api-client"]
  card -->|"domain concepts, terms or boundaries"| md["model-domain"]
```

To force a skill, name it: "Use `model-domain` on the billing module."

| You ask | Skills that load |
|---|---|
| "Add a discount rule to `Checkout` and cover it with a spec." | `heads-down` with `ruby-baseline` |
| "Orders sometimes get charged twice. Find out why before changing anything." | `heads-down` (bug fix: reproduce in a failing test first) with `ruby-baseline` |
| "Create a service that refunds an order and reports why it failed." | `create-service-object` |
| "Shipping cost differs per carrier. Give me one entry point." | `create-service-object` and its `references/calculator.md` |
| "Wrap the Acme billing API: token auth, retries, and only the fields we use." | `integrate-api-client` |
| "We call it Client, Customer and Account. Which is it?" | `model-domain` (Language mode) |

## Skills

| Skill | Loads | What it covers |
|---|---|---|
| `ruby-baseline` | Any plain Ruby or gem change | Ruby floor (gemspec, else CI matrix, else `.ruby-version`), where the first test goes, one spec style (RSpec, or the same rules in Minitest), YARD on changed public APIs, `# frozen_string_literal: true`, review severity. YARD details in `references/yard.md`. |
| `create-service-object` | On demand | A service class with `.call` and the one result contract, `{ success:, response: }`. Variant calculators behind `Factory.for(entity)` are in `references/calculator.md`. |
| `integrate-api-client` | On demand | An external API client in five layers: Auth, Client, Fetcher, Builder, Entity. Layer detail in `LAYERS.md`. |
| `model-domain` | On demand | Three modes: Model (concepts around their invariants), Language (settle shared terms), Boundaries (bounded-context leakage, in `references/boundaries.md`). |

`integrate-api-client` treats every vendor response as untrusted until the Builder keeps only allowlisted fields:

```mermaid
flowchart LR
  api["Vendor API"] -->|"raw response, untrusted"| client["Client: classifies errors as transient or permanent"]
  auth["Auth: cached token, refreshed before expiry"] -->|"token"| client
  client --> fetcher["Fetcher: retries transient errors with backoff"]
  fetcher --> builder["Builder: keeps only ATTRIBUTES fields"]
  builder -->|"allowlisted fields"| entity["Entity: .find and .search"]
```

Transient errors are timeouts, connection errors and HTTP 429, 502, 503 and 504; a 500 is permanent. The Fetcher honors a 429 `retry_after`, capped because the vendor supplies it.

## Repository layout

```text
skills/<name>/SKILL.md   one skill; optional references/ and assets/ beside it
directory.json           skill registry, read by the validator
skills.sh.json           skill groups: Baseline, Patterns, Domain
personal-evals/          eval scenarios, not loaded by agents
spec/                    test for the validator
scripts/                 validators
docs/                    maintainer notes
```

## Contributing

CI (`.github/workflows/ecosystem-validation.yml`) runs these four commands. Run them before opening a pull request:

```sh
ruby scripts/validate-ecosystem.rb
bash scripts/validate-evals.sh
ruby spec/validate_ecosystem_spec.rb
npx -y markdownlint-cli2@0.24.2 '**/*.md'
```

`validate-ecosystem.rb` checks that every skill in `directory.json` has a `SKILL.md` and that no tracked `.md` or `.json` file names a removed skill, except `CHANGELOG.md` and the Migration table below. To also check pack dependencies and duplicate skill names across packs, clone the sibling repos next to this one and pass a registry. Duplicates are only found along `depends_on`, so list each pack's dependencies:

```json
{
  "packs": {
    "igmarin/agnostic-planning-skills": { "source": "igmarin/agnostic-planning-skills" },
    "igmarin/ruby-core-skills": { "source": "igmarin/ruby-core-skills", "depends_on": ["igmarin/agnostic-planning-skills"] },
    "igmarin/rails-agent-skills": { "source": "igmarin/rails-agent-skills", "depends_on": ["igmarin/ruby-core-skills"] }
  },
  "default_stack": ["igmarin/agnostic-planning-skills", "igmarin/ruby-core-skills", "igmarin/rails-agent-skills"]
}
```

```sh
ruby scripts/validate-ecosystem.rb --registry path/to/registry.json
```

Where a change belongs:

- Plain Ruby rules go here. Anything that needs Rails goes in rails-agent-skills. Process (acceptance criteria, test loop, review, PR) goes in agnostic-planning-skills; cards here do not repeat it.
- `create-service-object` owns the service result contract. Other cards link to it instead of defining their own.
- A new skill is registered in `directory.json` and added to a group in `skills.sh.json`.
- Examples and templates go in the skill's `assets/` or `references/`, loaded only when needed.
- Descriptions follow [docs/skill-description-strategy.md](docs/skill-description-strategy.md).
- Agent-facing repo rules are in [AGENTS.md](AGENTS.md).

## Migration

Removed skills and what replaces them:

| Removed | Use |
|---|---|
| `skill-router`, `work-router` | No router. `intake` for tickets, `heads-down` for the test loop, `ship-gate` for review and the draft PR (agnostic-planning-skills). |
| `tdd-process`, `refactor-process`, `code-workflow` | `heads-down` with `ruby-baseline`. For a refactor, `heads-down` commits characterization tests first. |
| `review-process`, `security-review-process`, `respond-to-review` | `ship-gate` Review mode: findings only on someone else's PR, fixes for review comments on your own |
| `test-planning-process`, `generate-tdd-tasks` | `intake` (AC with proof) and the first-test table in `ruby-baseline` |
| `triage-bug` | `heads-down` (a bug starts as a failing test that reproduces it) with the first-test table in `ruby-baseline` |
| `write-yard-docs` | YARD section of `ruby-baseline` and `ruby-baseline/references/yard.md` |
| `implement-calculator-pattern` | `create-service-object/references/calculator.md` |
| `define-domain-language` | `model-domain` (Language mode) |
| `review-domain-boundaries` | `model-domain` (Boundaries mode) |

## License

[MIT](LICENSE)
