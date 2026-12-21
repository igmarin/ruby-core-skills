---
name: create-service-object
license: MIT
description: Use when creating or refactoring a Ruby service class with a `.call` entry point and a success/response result hash, including batch, validator, orchestrator and variant-calculator services.
metadata:
  version: 2.0.0
  user-invocable: "true"
---
# Create Service Object

This card owns the one service result contract for Ruby and Rails code. If the project already has a different contract, keep the project's.

## Result contract

```ruby
{ success: true,  response: { order: { id: 42 } } }
{ success: false, response: { error: { message: 'Out of stock' } } }
```

- `response` holds serialized data, not persistence objects (ActiveRecord, ROM).
- Error messages are constants in `UPPER_SNAKE_CASE`. Never put sensitive exception details (SQL, vendor bodies, credentials) in them.
- Preserve the existing result shape when you change an established service.

## Rules

1. Entry point: `def self.call(...) = new(...).call`. Keep `#call` at 20 lines or fewer; extract sub-services when it grows.
2. Validate inputs at the top of `#call` and return the error result when they are invalid.
3. Rescue only expected domain or transport errors that this service can recover from. Convert them to the error result and log once with the project logger. Let unexpected errors raise, so monitoring, transaction rollback and job retries still work.
4. Wrap a transaction only around multi-step writes that must be atomic.
5. No HTTP or UI concerns. One responsibility per service. Sanitize dynamic SQL.
6. YARD on `self.call` and `#call` separately, with the exact hash shape in `@return`.
7. Add or update `services/<module>/README.md` for the module (template in `assets/module_readme_template.md`).

## Patterns

| Pattern | Use when | Shape |
|---------|----------|-------|
| Standard | One use case with inputs | `self.call` → `new(...).call` |
| Batch | Many items, partial success allowed | Per-item rescue; `response: { successful: [], failed: [] }` |
| Class-only | No instance state (validators, formatters) | Class methods only, no `initialize` |
| Orchestrator | Several sub-services in order | Return the first failed sub-result; no rescue of its own |
| Calculator | Several variants of one calculation | `Factory.for(entity).calculate` returns a number or `nil`, not the result contract. When a caller needs the contract (an exposed use case, an error to report), wrap it in a Standard service. See `references/calculator.md` |

```ruby
# DomainError is the project-defined recoverable error.
def call
  return { success: false, response: { error: { message: MISSING_ORDER } } } if @order_id.nil?

  { success: true, response: { order: serialize(order) } }
rescue DomainError => e
  logger.error({ event: 'orders.create_failed', error_class: e.class.name }.to_json)
  { success: false, response: { error: { message: PROCESSING_FAILED } } }
end
```

```ruby
# Orchestrator: stop at the first failure.
def call
  user_result = Users::Create.call(@params)
  return user_result unless user_result[:success]

  Workspaces::Setup.call(user_id: user_result[:response][:user][:id])
end
```

## Spec

Spec path mirrors the service: `spec/services/<module>/<name>_spec.rb`.

```ruby
RSpec.describe Orders::Create do
  describe '.call' do
    subject(:result) { described_class.call(order_id: order_id, gateway: gateway) }

    let(:order_id) { 42 }
    let(:gateway) { instance_double(Payments::Gateway, charge: true) }

    it { is_expected.to include(success: true) }

    context 'when the order id is missing' do
      let(:order_id) { nil }

      it { expect(result[:response][:error][:message]).to eq(described_class::MISSING_ORDER) }
    end
  end
end
```

Inject collaborators and double the instance with `instance_double`. Avoid class-level stubs such as `allow(Payments::Gateway).to receive(:charge)`.

## On demand

- `assets/examples.md`: controller usage, batch, validator, orchestrator.
- `assets/service_skeleton.md` and `assets/template.rb`: starting files.
- `assets/module_readme_template.md`: module README.
- `references/calculator.md`: variant calculators with a factory and a null fallback.
- External API calls inside a service: `integrate-api-client`.
