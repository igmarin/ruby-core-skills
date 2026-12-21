# Calculator pattern (variant dispatch)

Use when one calculation has several variants (per plan, carrier, region) and callers need one entry point.

Callers use only `Factory.for(entity).calculate`. The factory picks the variant service. Unknown or missing variants get `NullService`, which returns `nil` and never raises.

Calculators are the one exception to the service result contract: `calculate` returns a number or `nil`. When a caller needs `{ success:, response: }`, wrap the call in a Standard service:

```ruby
def call
  total = PricingCalculator::Factory.for(@order).calculate
  return { success: false, response: { error: { message: NOT_PRICEABLE } } } if total.nil?

  { success: true, response: { total: total } }
end
```

| Component | Job |
|-----------|-----|
| `Factory` | Look up the variant in `SERVICE_MAP`; fall back to `NullService` |
| `BaseService` | `calculate` returns `compute_result` only when `should_calculate?` is true |
| `NullService` | `should_calculate?` is false; `calculate` returns `nil` |
| Concrete service | Override `should_calculate?` (call `super` first) and `compute_result` |

## Layout

```text
services/pricing_calculator/
  factory.rb
  base_service.rb
  null_service.rb
  standard_pricing_service.rb
  premium_pricing_service.rb
```

## Implementation

```ruby
# frozen_string_literal: true

module PricingCalculator
  # Single entry point for price calculation.
  class Factory
    SERVICE_MAP = {
      'standard' => StandardPricingService,
      'premium' => PremiumPricingService
    }.freeze

    # @param order [Order, nil]
    # @return [BaseService] the variant service, or NullService
    def self.for(order)
      SERVICE_MAP.fetch(order&.plan&.name, NullService).new(order)
    end
  end
end
```

```ruby
# frozen_string_literal: true

module PricingCalculator
  # Shared guard and template for variant services.
  class BaseService
    def initialize(order)
      @order = order
    end

    # @return [Numeric, nil] nil when the variant does not apply
    def calculate
      return nil unless should_calculate?

      compute_result
    end

    private

    def should_calculate?
      !@order.nil? && @order.plan&.active?
    end

    def compute_result
      raise NotImplementedError, "#{self.class}#compute_result must be implemented"
    end
  end
end
```

```ruby
# frozen_string_literal: true

module PricingCalculator
  # Fallback for unknown or missing variants.
  class NullService < BaseService
    private

    def should_calculate? = false
    def compute_result = nil
  end
end
```

```ruby
# frozen_string_literal: true

module PricingCalculator
  class StandardPricingService < BaseService
    DISCOUNT = 0.10

    private

    def should_calculate?
      super && @order.plan.name == 'standard'
    end

    def compute_result
      @order.base_price * (1 - DISCOUNT)
    end
  end
end
```

## Specs

Cover these contexts for the factory and each concrete service: named variant, inactive plan, nil plan, unknown variant, nil entity.

```ruby
RSpec.describe PricingCalculator::Factory do
  describe '.for' do
    subject(:service) { described_class.for(order) }

    let(:order) { build_stubbed(:order, plan: plan) }
    let(:plan) { build_stubbed(:plan, name: 'standard', active: true) }

    it { is_expected.to be_a(PricingCalculator::StandardPricingService) }

    context 'when the plan name is unknown' do
      let(:plan) { build_stubbed(:plan, name: 'enterprise', active: true) }

      it { is_expected.to be_a(PricingCalculator::NullService) }
    end

    context 'when the plan is nil' do
      let(:plan) { nil }

      it { is_expected.to be_a(PricingCalculator::NullService) }
    end

    context 'when the order is nil' do
      let(:order) { nil }

      it { expect(service.calculate).to be_nil }
    end

    context 'when the plan is inactive' do
      let(:plan) { build_stubbed(:plan, name: 'standard', active: false) }

      it { expect(service.calculate).to be_nil }
    end
  end
end
```

```ruby
RSpec.describe PricingCalculator::StandardPricingService do
  subject(:result) { described_class.new(order).calculate }

  let(:order) { build_stubbed(:order, base_price: 100, plan: build_stubbed(:plan, name: 'standard', active: true)) }

  it { is_expected.to eq(90) }

  context 'when the plan is inactive' do
    let(:order) { build_stubbed(:order, base_price: 100, plan: build_stubbed(:plan, name: 'standard', active: false)) }

    it { is_expected.to be_nil }
  end
end
```

## Pitfalls

| Pitfall | Fix |
|---------|-----|
| `SERVICE_MAP` key differs from the stored value | Keys must match the stored value exactly; a typo silently falls back to `NullService` |
| No spec for the fallback | Add unknown-variant and nil contexts, or fallback regressions go unnoticed |
| Callers instantiate a variant service directly | Route through `Factory.for`; direct calls skip the fallback |
| Concrete `should_calculate?` skips `super` | Always call `super` first; it holds the nil and active guards |
