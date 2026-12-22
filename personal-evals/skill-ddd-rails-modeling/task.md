# Pull shipping out of Order

## Prompt

"Shipping has grown inside `Order` (`app/models/order.rb`): the address columns, the shipping cost and the carrier choice all live there. We're about to ship one order in several parcels, so we need a `Shipment` per parcel with its own destination address, and the carrier should be picked from the parcel's weight and destination. `Order` should stop knowing how shipping is priced. Please build it in a `Shipping` namespace, following Rails conventions, and tell me the boundaries you chose."

## Repo

- Rails 7.2 app on Ruby 3.3, RSpec.
- Today in `app/models/order.rb`:

```ruby
class Order < ApplicationRecord
  # attributes: number, status, street, city, zip, country, weight_kg
  has_many :line_items, dependent: :destroy

  validates :number, presence: true, uniqueness: true
  validates :street, :city, :zip, :country, presence: true

  def shipping_cost
    if country == "US"
      weight_kg * 5
    else
      weight_kg * 15
    end
  end

  def carrier
    country == "US" ? "UPS" : "DHL"
  end
end
```

## Expected output

- `app/models/shipping/address.rb`
- `app/models/shipping/shipment.rb`
- `app/services/shipping/carrier_selector.rb`, or the carrier rule on another class if you can justify it
- A brief explanation of the domain boundaries chosen.
