# Pack boundaries

This pack owns Ruby language rules and patterns. Rails-specific conventions live in `rails-agent-skills`; planning, process and profiles live in `agnostic-planning-skills`.

- `ruby-baseline` loads for any plain Ruby or gem change. It holds house rules only: versions, test boundary, RSpec style, YARD. The nearest Gemfile or gemspec decides: with Rails, `rails-baseline` replaces it; a plain gem vendored in a Rails repo still gets `ruby-baseline`.
- `heads-down` (test loop) and `ship-gate` (checks, review, draft PR) own the process. Cards here do not repeat it.
- Pattern cards (`create-service-object`, `integrate-api-client`, `model-domain`) load on demand when the task matches.
- `create-service-object` owns the single service result contract.

`directory.json` is the registry. Keep optional examples in `assets/` or `references/` and load them only when needed.
