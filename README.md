# Ruby Core Skills

Instructions that teach a coding agent (Claude Code, Codex, Cursor, Cline and others) how to write plain Ruby well: service objects with a predictable result shape, layered API clients that treat vendor data as untrusted, domain models built around their rules, YARD docs, bug triage, and test-first changes.

Each skill is a Markdown file. The agent reads a skill's short description and loads the full instructions only when your request matches, so you stop pasting the same guidance into every session.

Nothing here depends on Rails. Rails apps get these skills plus the Rails-specific ones from [rails-agent-skills](https://github.com/igmarin/rails-agent-skills).

## How the packs fit together

| Pack | Role |
|---|---|
| **ruby-core-skills** (this repo) | Plain-Ruby patterns and `code-workflow`, the general process for changes, refactors and reviews. |
| [rails-agent-skills](https://github.com/igmarin/rails-agent-skills) | Rails features, reviews, migrations, security, jobs, engines. Builds on this pack. |
| [agnostic-planning-skills](https://github.com/igmarin/agnostic-planning-skills) | `work-router`, which picks the right skill when a request is vague, plus planning skills. Required by this pack. |

```mermaid
flowchart LR
  rails["<b>rails-agent-skills</b><br/>Rails-specific skills"]
  core["<b>ruby-core-skills</b><br/>this repo"]
  plan["<b>agnostic-planning-skills</b><br/>work-router, planning"]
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
| "Add a discount rule to `Checkout` and cover it with a spec." | `code-workflow` (behavior change) |
| "Wrap the Acme billing API: token auth, retries, and only the fields we use." | `integrate-api-client` |
| "Create a service that refunds an order and reports why it failed." | `create-service-object` |
| "Shipping cost differs per carrier. Give me one entry point." | `implement-calculator-pattern` |
| "Orders sometimes get charged twice. Find out why before changing anything." | `triage-bug` |
| "Break this PRD into tasks I can do test-first." | `generate-tdd-tasks` |

To force a specific skill, name it: "Use `write-yard-docs` on `lib/billing/invoice.rb`." When a request could go several ways, `work-router` picks one.

### `code-workflow` modes

`code-workflow` runs only the mode that matches the request:

```mermaid
flowchart LR
  req["Request"] --> mode{"What kind?"}
  mode -- "new or changed behavior" --> bc["Behavior change<br/>failing test first"]
  mode -- "same behavior, better shape" --> rf["Refactor<br/>coverage first"]
  mode -- "diff or feedback" --> rv["Review<br/>findings with file:line"]
  mode -- "untrusted input, auth" --> sec["Security<br/>trace the boundary"]
```

| Mode | What happens |
|---|---|
| Behavior change | Read the project's instructions and one neighboring file, write a focused failing test, make the smallest change, rerun. |
| Refactor | State the behavior being kept, check coverage, make one structural change, run the tests. |
| Review | Treat the diff as the source of truth and report defects with file, line, scenario and consequence. For feedback you received, map each comment to a change, a test or a reasoned reply. |
| Security | Trace untrusted input and authorization boundaries. Flag injection, access bypass, unsafe deserialization and exposed credentials without repeating any secret. |

Docs, reviews and mechanical changes don't get a test-first step.

## Skills

### Domain

| Skill | What it does |
|---|---|
| `define-domain-language` | Turns fuzzy business terms into a shared glossary before code gets renamed. |
| `model-domain` | Maps concepts to entities, value objects (`Data.define`), aggregates and services, starting from the rules each one must protect. |
| `review-domain-boundaries` | Finds bounded contexts, language leaking between modules, and ownership problems. |

### Patterns

| Skill | What it does |
|---|---|
| `create-service-object` | A service class with `.call` as its entry point and a fixed `{ success:, response: }` result. |
| `implement-calculator-pattern` | Variant-based calculators behind one `Factory.for(entity)` entry point. |
| `integrate-api-client` | An external API client in five layers (auth, client, fetcher, builder, entity), with expiring tokens, retries on timeouts, 429 and 502–504, and an allowlist for vendor fields. |
| `write-yard-docs` | YARD docs for public methods: `@param`, `@return` and `@raise`, with examples where they help. |

How the `integrate-api-client` layers pass data. Vendor responses stay untrusted until the Builder keeps only allowlisted fields:

```mermaid
flowchart LR
  api[("Vendor API")] -->|"raw JSON (untrusted)"| client["Client<br/>errors classified:<br/>transient or permanent"]
  auth["Auth<br/>cached, expiring token"] -->|token| client
  client --> fetcher["Fetcher<br/>retries with backoff"]
  fetcher --> builder["Builder<br/>allowlist ATTRIBUTES"]
  builder -->|"safe fields only"| entity["Entity<br/>.find / .search"]
```

### Workflow

| Skill | What it does |
|---|---|
| `code-workflow` | Test-first changes, refactors, reviews and security passes (see the modes above). |
| `triage-bug` | Reproduces a bug with a failing test at the right layer (request, service or unit) before any fix. |
| `generate-tdd-tasks` | Breaks a feature or PRD into ordered tasks, each one a failing test followed by the code that passes it. |

## Conventions

Code produced with these skills follows a few rules, also listed in [AGENTS.md](AGENTS.md):

- `# frozen_string_literal: true` at the top of every Ruby file.
- YARD docs, in English, for new or changed public methods.
- Standard Ruby or RuboCop defaults unless the project configures otherwise.
- Behavior changes start with a failing test.

## Repository layout

```text
skills/<name>/SKILL.md   one skill; optional EXAMPLES.md, references and assets/ next to it
directory.json           registry of every skill path (checked by the validator)
skills.sh.json           the groups shown above, used by installers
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
- A skill's `description` says when to use it, not how; the procedure goes in the body. See [docs/skill-description-strategy.md](docs/skill-description-strategy.md).
- Plain-Ruby rules belong here. Anything that needs Rails belongs in rails-agent-skills.

## Migration

| Old process/router | Use |
|---|---|
| `skill-router` | shared `work-router` |
| `tdd-process`, `refactor-process`, `review-process`, `security-review-process`, `respond-to-review` | `code-workflow` in the matching mode |
| `test-planning-process` | `generate-tdd-tasks` |

## License

[MIT](LICENSE)
