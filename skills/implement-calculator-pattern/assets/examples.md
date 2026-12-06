# implement-calculator-pattern examples

1) Factory usage example (Ruby)

```ruby
calculator = ShippingCalculator::Factory.for(shipment)
cost = calculator.calculate
```

2) Null service behavior

`ShippingCalculator::NullService#calculate` returns `nil` and never raises, so callers handle the no-op case with a nil check.

3) Lookup

- The factory looks up the variant in `SERVICE_MAP` with `fetch(variant, NullService)`; an unknown or missing variant falls back to `NullService`.

1) Required verification shape

- Factory, BaseService, NullService, and concrete services each get their own RED command and GREEN checkpoint.
- Concrete services mirror contexts for named variant, inactive plan, nil plan, and unknown variant when applicable.
- BaseService raises `NotImplementedError, "#{self.class}#compute_result must be implemented"` until a concrete service implements the calculation.
