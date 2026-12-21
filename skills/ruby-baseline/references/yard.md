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

## Advanced tags

```ruby
# @abstract Subclasses return the queue name.
# @return [String]
def queue_name = raise(NotImplementedError)

# @deprecated Use {NewService.call}. Removed in 3.0.
def old_method; end

# @api private
def internal_reset!; end

# @yield [record] each result
# @yieldparam record [User]
# @yieldreturn [void]
def each_result(&block); end

# @overload find(id)
#   @param id [Integer]
#   @return [User]
# @overload find(ids)
#   @param ids [Array<Integer>]
#   @return [Array<User>]
def find(id_or_ids); end
```

## Tagged notes

Tagged notes explain the why that the contract cannot. They sit next to the code they explain (a constant or a line in a method body), not in the YARD block.

| Trigger | Tag |
|---------|-----|
| Business-rule constant (rate, cap, threshold) | `NOTE:` with the rule's source or owner |
| Deferred work or known shortcut | `TODO:` with ticket or next step |
| Workaround for a bug or external limit | `HACK:` or `FIXME:` with the upstream issue |
| Measured performance trade-off | `OPTIMIZE:` with the measurement |

```ruby
# Bad: no context
# TODO: fix this

# Good
# NOTE: 50% cap set by pricing policy v3 (PRI-118, owner: pricing-team).
MAX_DISCOUNT = 0.50

# TODO: replace TIER_RATES with a DB lookup (PRI-482; blocked on legal).
# HACK: upstream gem swallows timeouts (repo/issue#412); retry once until patched.
# OPTIMIZE: N+1 on associations.each; p95 = 840ms. Preload when list > 50.
```
