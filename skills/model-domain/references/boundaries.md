# Boundary review reference

## Leak search

Adjust context names and paths to the project.

```bash
# References from one context into another
rg 'Billing::[A-Z]' lib/fleet/ app/services/fleet/
rg 'Fleet::[A-Z]' lib/billing/ app/services/billing/

# Callbacks that trigger foreign side effects
rg 'after_(create|update|save|commit).*(Job|Mailer)' lib/ app/
```

## Ownership direction

State which context owns a capability and what the other context must not do.

| Kind | Good | Bad |
|------|------|-----|
| State | Billing owns invoice state; Fleet never writes invoice columns | Billing and Fleet both write invoice state |
| Trigger | Billing owns invoice generation; Fleet emits an event | `Fleet::Vehicle` calls `Billing::InvoiceGenerator` |
| Validation | Fleet owns availability rules; Billing reads a read model | `Billing::InvoiceService` calls `Fleet::Vehicle.available?` |
| Side effect | Billing sends invoice email after creating it | `Fleet::Reservation` `after_save` creates an invoice |
| Crossing | Fleet publishes `ReservationCompleted`; Billing subscribes | `Billing::InvoiceService.new.call(Fleet::Reservation.last)` |

## Example: leakage and smallest fix

Before: Billing mutates Fleet state.

```ruby
class Billing::InvoiceService
  def call(reservation_id)
    reservation = Fleet::Reservation.find(reservation_id)
    reservation.update!(status: :invoiced) # Billing writes Fleet state
    create_invoice(reservation)
  end
end
```

After: Fleet emits an outcome; Billing reacts without Fleet constants.

```ruby
class Fleet::Reservation < ApplicationRecord
  def complete!
    update!(status: :completed)
    ReservationCompletedJob.perform_later(id)
  end
end

class Billing::InvoiceService
  def call(reservation_id:, amount_cents:)
    create_invoice(reservation_id:, amount_cents:)
  end
end
```

```text
Severity: High
Contexts: Billing -> Fleet
Leaked term: reservation.update!(status: :invoiced)
Risk: Billing owns a Fleet state transition; Fleet lifecycle changes break Billing silently.
Smallest fix: Fleet emits ReservationCompleted; Billing reacts without touching Fleet models.
```

## Pitfalls

| Pitfall | Instead |
|---------|---------|
| Every module becomes a bounded context | Most apps have a few real contexts |
| Reviewing folders, not language | Folder structure does not prove a boundary |
| Fixing leakage with a shared utility module | Shared utils hide the ownership problem |
| Recommending a rewrite first | Start with the smallest credible fix |
| Ownership is "whoever needs it" | Name the owner before drawing the boundary |
