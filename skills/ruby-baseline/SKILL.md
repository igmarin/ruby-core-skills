---
name: ruby-baseline
license: MIT
description: Use when writing, testing or reviewing Ruby (.rb, .rake, .gemspec, exe/ scripts) in a plain Ruby project or gem, judged by the nearest Gemfile or gemspec, so a gem vendored in a Rails repo counts; not for Rails apps or engines (rails-baseline), questions, or tool DSLs such as Fastfile or Podfile.
metadata:
  version: 1.1.0
  user-invocable: "true"
---
# Ruby Baseline

House rules for plain Ruby and gems. Process (AC, test loop, lint, review, PR) lives in `heads-down` and `ship-gate`; this card only constrains the code. Repo config beats it: `.rubocop.yml`, `.standard.yml`, `.yardopts`, `AGENTS.md`, and the nearest neighbor file.

## Before writing

- If the nearest `Gemfile` or `.gemspec` depends on `rails` or `railties`, stop using this card and load `rails-baseline`.
- Tool DSL files (`Fastfile`, `Podfile`, `Dangerfile`, `Brewfile`, `Vagrantfile`) are out of scope: make only the asked change and apply no rule below.
- Ruby floor: `required_ruby_version` in the gemspec, else the lowest Ruby in the CI matrix, else `.ruby-version` (in a gem that file is the dev Ruby, not the floor). Dependencies: the gemspec bounds, not only `Gemfile.lock`.
- Stay at or below the floor: endless methods need 3.0, hash shorthand `{ x: }` 3.1, `Data.define` 3.2, `it` 3.4. Below 3.0, give `create-service-object`'s `self.call` a normal body.
- Read one neighbor per layer you touch (not the file you are changing) and copy its shape.

## Code

- `# frozen_string_literal: true` is the first line of every new Ruby file, after the shebang if there is one. Add it to an existing file only when the linter requires it and the tests still pass.
- No RuboCop or Standard in the Gemfile: do not add one; run `ruby -wc` on changed files.
- Services follow `create-service-object` and its result contract. An existing service keeps its shape. Never add a second shape.
- English for identifiers, logs, comments and messages.
- Gems: new constants go under the gem's top-level module; no patches to core or other gems' classes unless that is the gem's purpose. Add a CHANGELOG line for user-visible changes when the repo keeps one. Bump `version.rb` only when the task is a release.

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

Run it. It must fail on an assertion that names the missing behavior. For new code, a missing constant or method is expected: add the empty class or method and rerun. Fix a setup error (load path, fixture, config) where it is; do not change layers to avoid it.

## Spec style

Minitest repos apply the same rules in Minitest style.

- `RSpec.describe` takes the constant. `describe '.call'` or `'#method'`, `subject(:result)`, `context 'when ...'`.
- Collaborators: inject an `instance_double` as a keyword argument. Class-method stubs only in two cases: (1) the code builds the collaborator and the AC does not cover changing that: `allow(Client).to receive(:new).and_return(client)`; (2) a third-party SDK that only has class methods: stub that method (`allow(VendorSdk).to receive(:fetch)`). Never add an argument to an existing public `initialize` only to inject a double. This rule beats the stub note in `create-service-object`.
- `let` by default; `let!` only when the object must exist before the action.
- Example names: present tense, no "should", no "and". Two outcomes mean two examples.
- External HTTP: WebMock or VCR, no real network. Fixtures are synthetic; never paste a real vendor payload.

## YARD on changed public APIs

- One-line summary on each new public class and module.
- `@param` per argument (a public `initialize` included), `@option` per hash key, `@return`, one `@raise` per exception class that escapes to callers. Public but internal: `@api private`.
- When `yard` is in the Gemfile, run `yard stats --list-undoc` and fix what you added.
- Tagged notes: `TODO(owner, TICKET): next step`; `NOTE:` names the rule's source or owner, `HACK:` and `FIXME:` the upstream issue, `OPTIMIZE:` the measurement. Examples and the `@since` trap: `references/yard.md`.

## Review severity

`ship-gate` fixes Critical and High. Ground each finding in a file:line of the diff.

- Critical: a secret or real vendor payload in code or fixtures; string `eval`, or `send`, `public_send` or `const_get` on untrusted input; `Marshal.load` or `YAML.unsafe_load` (`YAML.load` before Psych 4) on untrusted data; shell interpolation in `system`, backticks or `Open3`.
- High: wrong behavior, a crash, a missing AC, a gem rule above broken, a public API break without a CHANGELOG line.
- Medium: another house rule broken, or structure. Low: naming or style the linter misses.

On demand: `create-service-object` (services, result contract, calculators), `integrate-api-client` (external HTTP APIs), `model-domain` (domain modeling, shared terms, boundaries).
