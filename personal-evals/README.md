# Personal evals

Open scenarios for `ruby-skill-bench`. Each folder targets a skill that lives in this repo.

Repo fixtures sit at the scenario root (for example `app/models/order.rb`), because the bench copies the whole folder into the agents' working directory. Do not use `source/`: it lands at the wrong path and is inlined into the skill run's prompt only. The judge sees only the final answer and the diff, and the bench runs no commands, so criteria describe what the answer or diff shows.

| Scenario | Target skill |
|----------|----------------|
| `skill-ddd-rails-modeling` | `model-domain` |
| `skill-ruby-service-objects` | `create-service-object` |
| `ruby-baseline-gem-floor-27` | `ruby-baseline` |
| `ruby-baseline-class-method-sdk` | `ruby-baseline` |
| `ruby-baseline-fastlane-ios` | `ruby-baseline` (should not apply) |

The bug-triage scenario was removed in 3.0.0 with its skill; bug reproduction now lives in `heads-down` bug mode (agnostic-planning-skills).

```bash
bash scripts/validate-evals.sh
```
