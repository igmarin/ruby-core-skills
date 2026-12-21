# YARD reference

## Method-level

```ruby
# Transfers an animal between shelters.
# @param params [Hash] transfer parameters
# @option params [Integer] :source_shelter_id
# @option params [Integer] :target_shelter_id
# @return [Hash] `{ success: Boolean, response: Hash }`
# @raise [InvalidShelterError] when a shelter does not exist
# @example
#   TransferService.call(source_shelter_id: 1, target_shelter_id: 2)
def self.call(params)
```

## yard stats

A `@since` on a parent makes undocumented children look documented in `yard stats --list-undoc`; read those children.

## Tagged notes

Tagged notes explain the why that the contract cannot. They sit next to the code they explain (a constant or a line in a method body), not in the YARD block.

| Trigger | Tag |
|---------|-----|
| Business-rule constant (rate, cap, threshold) | `NOTE:` with the rule's source or owner |
| Deferred work or known shortcut | `TODO(owner, TICKET):` with the next step |
| Workaround for a bug or external limit | `HACK:` or `FIXME:` with the upstream issue |
| Measured performance trade-off | `OPTIMIZE:` with the measurement |

```ruby
# Bad: no context
# TODO: fix this

# Good
# NOTE: 50% cap set by pricing policy v3 (PRI-118, owner: pricing-team).
MAX_DISCOUNT = 0.50

# TODO(pricing-team, PRI-482): replace TIER_RATES with a DB lookup; blocked on legal.
# HACK: upstream gem swallows timeouts (repo/issue#412); retry once until patched.
# OPTIMIZE: N+1 on associations.each; p95 = 840ms. Preload when list > 50.
```
