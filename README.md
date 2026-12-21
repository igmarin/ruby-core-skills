# Ruby Core Skills

Instructions that teach a coding agent (Claude Code, Codex, Cursor, Cline and others) how to write plain Ruby the way you want it: house rules for any Ruby change, service objects with one predictable result shape, layered API clients that treat vendor data as untrusted, and domain models built around their rules.

Each skill is a Markdown file. The agent reads a skill's short description and loads the full instructions only when your request matches.

Nothing here depends on Rails. Rails apps get these cards plus the Rails-specific ones from [rails-agent-skills](https://github.com/igmarin/rails-agent-skills).

## How the packs fit together

| Pack | Role |
|---|---|
| **ruby-core-skills** (this repo) | `ruby-baseline` (house rules for plain Ruby and gems) and on-demand Ruby pattern cards. |
| [rails-agent-skills](https://github.com/igmarin/rails-agent-skills) | `rails-baseline` and Rails cards: migrations, security, jobs, engines. Builds on this pack. |
| [agnostic-planning-skills](https://github.com/igmarin/agnostic-planning-skills) | The process: `intake` (acceptance criteria), `heads-down` (test loop), `ship-gate` (checks, review, draft PR). Required by this pack. |

```mermaid
flowchart LR
  rails["<b>rails-agent-skills</b><br/>rails-baseline, Rails cards"]
  core["<b>ruby-core-skills</b><br/>this repo"]
  plan["<b>agnostic-planning-skills</b><br/>intake, heads-down, ship-gate"]
  rails -- builds on --> core -- builds on --> plan
```

The `ruby-rails` profile installs all three.

## Install

### Option 1: the `ruby-rails` profile (recommended)

Clone the planning pack into the folder where you keep projects and run its setup script. It clones or updates the sibling repos next to it, then installs the profile into `~/.agents/skills`:

```sh
git clone https://github.com/igmarin/agnostic-planning-skills.git
cd agnostic-planning-skills
bash scripts/setup-profile.sh ruby-rails
```

Run the same command later to update. The script stops before changing anything if a sibling checkout has uncommitted work.

> **Claude Code users:** the script writes to `~/.agents/skills`, but Claude Code reads `~/.claude/skills`. Link the skills from the same checkout:
>
> ```sh
> bash scripts/link-claude-skills.sh
> ```
>
> It never overwrites your own copy of a skill or a link to somewhere else; it tells you how to switch instead. Or use Option 2 with `-a claude-code`, which links the skills for you.

### Option 2: `npx skills`, without cloning

```sh
npx skills add igmarin/agnostic-planning-skills -g --skill '*' -a claude-code codex -y
npx skills add igmarin/ruby-core-skills -g --skill '*' -a claude-code codex -y
```

- `-a` takes the agents you use, separated by spaces. For the full list of IDs, run `npx skills list --agent x`: the error message lists every valid agent.
- Replace `'*'` with a name, for example `--skill integrate-api-client`, to install a single skill.
- `npx skills update -g` refreshes installed skills but never adds new ones. Run `add` again when a new skill ships.

More detail: [profile setup guide](https://github.com/igmarin/agnostic-planning-skills/blob/main/docs/profile-migration.md).

## Using the skills

Describe the task and the agent loads the skill that matches:

| You ask | Skill that picks it up |
|---|---|
| "Add a discount rule to `Checkout` and cover it with a spec." | `heads-down` with `ruby-baseline` |
| "Wrap the Acme billing API: token auth, retries, and only the fields we use." | `integrate-api-client` |
| "Create a service that refunds an order and reports why it failed." | `create-service-object` |
| "Shipping cost differs per carrier. Give me one entry point." | `create-service-object` (calculator reference) |
| "Orders sometimes get charged twice. Find out why before changing anything." | `heads-down` bug mode with `ruby-baseline` |
| "We call it Client, Customer and Account. Which is it?" | `model-domain` (Language mode) |

To force a specific skill, name it: "Use `model-domain` on the billing module."

## Skills

| Skill | Loads | What it does |
|---|---|---|
| `ruby-baseline` | Any plain Ruby or gem change | House rules: Ruby floor from the gemspec, where the first test goes, one spec style, YARD on changed public APIs, `frozen_string_literal`, review severity. |
| `create-service-object` | On demand | A service class with `.call` as its entry point and the one `{ success:, response: }` result contract. Includes variant calculators behind `Factory.for(entity)`. |
| `integrate-api-client` | On demand | An external API client in five layers (auth, client, fetcher, builder, entity), with expiring tokens, retries on timeouts, 429 and 502–504, and an allowlist for vendor fields. |
| `model-domain` | On demand | Three modes: model concepts around their invariants, settle shared terms, and review bounded-context leakage. |

How the `integrate-api-client` layers pass data. Vendor responses stay untrusted until the Builder keeps only allowlisted fields:

```mermaid
flowchart LR
  api[("Vendor API")] -->|"raw JSON (untrusted)"| client["Client<br/>errors classified:<br/>transient or permanent"]
  auth["Auth<br/>cached, expiring token"] -->|token| client
  client --> fetcher["Fetcher<br/>retries with backoff"]
  fetcher --> builder["Builder<br/>allowlist ATTRIBUTES"]
  builder -->|"safe fields only"| entity["Entity<br/>.find / .search"]
```

## Conventions

Code produced with these skills follows a few rules, also listed in [AGENTS.md](AGENTS.md):

- `# frozen_string_literal: true` at the top of every Ruby file.
- YARD docs, in English, for new or changed public methods.
- Standard Ruby or RuboCop defaults unless the project configures otherwise.
- Behavior changes start with a failing test.

## Repository layout

```text
skills/<name>/SKILL.md   one skill; optional references/ and assets/ next to it
directory.json           registry of every skill path (checked by the validator)
skills.sh.json           skill groups, used by installers
personal-evals/          evaluation scenarios, not loaded at runtime
scripts/                 validators
docs/                    maintainer docs
```

## Contributing

Run the checks before opening a pull request:

```sh
ruby scripts/validate-ecosystem.rb    # this pack only: registry, SKILL.md files, stale skill names
bash scripts/validate-evals.sh        # eval scenario metadata
ruby spec/validate_ecosystem_spec.rb
npx -y markdownlint-cli2@0.24.2 '**/*.md'
```

Without `--registry`, the validator checks only this pack. To also check dependencies and duplicate skill names across packs, clone the sibling repos next to this one and pass a registry file:

```json
{
  "packs": {
    "igmarin/agnostic-planning-skills": { "source": "igmarin/agnostic-planning-skills" },
    "igmarin/ruby-core-skills": { "source": "igmarin/ruby-core-skills" },
    "igmarin/rails-agent-skills": { "source": "igmarin/rails-agent-skills" }
  },
  "default_stack": ["igmarin/agnostic-planning-skills", "igmarin/ruby-core-skills", "igmarin/rails-agent-skills"]
}
```

```sh
ruby scripts/validate-ecosystem.rb --registry path/to/registry.json
```

- Register a new skill in `directory.json` and add it to a group in `skills.sh.json`.
- A skill's `description` is one "Use when ..." sentence of 300 characters or fewer. See [docs/skill-description-strategy.md](docs/skill-description-strategy.md).
- Plain-Ruby rules belong here. Anything that needs Rails belongs in rails-agent-skills. Process belongs in agnostic-planning-skills.

## Migration

| Removed | Use |
|---|---|
| `skill-router`, `work-router` | No router. `intake` for tickets, `heads-down` for the test loop, `ship-gate` for review and the draft PR (agnostic-planning-skills). |
| `tdd-process`, `refactor-process`, `code-workflow` | `heads-down` (refactor mode for refactors) with `ruby-baseline` |
| `review-process`, `security-review-process`, `respond-to-review` | `ship-gate` (review mode) |
| `test-planning-process`, `generate-tdd-tasks` | `intake` (AC with proof) and the first-test table in `ruby-baseline` |
| `triage-bug` | `heads-down` bug mode with the first-test table in `ruby-baseline` |
| `write-yard-docs` | YARD section of `ruby-baseline` and `ruby-baseline/references/yard.md` |
| `implement-calculator-pattern` | `create-service-object/references/calculator.md` |
| `define-domain-language` | `model-domain` (Language mode) |
| `review-domain-boundaries` | `model-domain` (Boundaries mode) |

## License

[MIT](LICENSE)
