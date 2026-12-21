# DDD Ruby Modeling Examples

## Value Object — Money

```ruby
# lib/money.rb
# Data.define (Ruby 3.2+) gives immutability, ==, eql? and hash for free.
Money = Data.define(:amount_cents, :currency) do
  def initialize(amount_cents:, currency: "USD")
    super(amount_cents: Integer(amount_cents), currency: currency.upcase.freeze)
  end
end
```

- **Modeling choice:** Value object — equality by value, immutable, no database identity needed.
- **Suggested home:** `lib/money.rb`
- **Avoid:** Adding a database table or mapping identity — this is a calculation value, not an entity.

## Application Service — CreateOrder

```ruby
# lib/orders/create_order.rb
module Orders
  class CreateOrder
    PRODUCT_NOT_FOUND = 'Product not found'

    def self.call(...) = new(...).call

    def initialize(user_id:, product_id:, quantity:, products:)
      @user_id = user_id
      @product_id = product_id
      @quantity = quantity
      @products = products
    end

    def call
      product = @products.find(@product_id)
      return { success: false, response: { error: { message: PRODUCT_NOT_FOUND } } } unless product

      order = Order.place(user_id: @user_id, product: product, quantity: @quantity)
      { success: true, response: { order: { id: order.id, total_cents: order.total_cents } } }
    end
  end
end
```

- **Modeling choice:** Application service — coordinates one use case. It returns the `create-service-object` result contract.
- **Suggested home:** `lib/orders/create_order.rb`
- **Avoid:** Callback chains on `Order` or leaking use-case orchestration.

## Domain Event — OrderCreated

```ruby
# lib/orders/order_created_event.rb
module Orders
  class OrderCreatedEvent
    attr_reader :order_id, :occurred_at

    def initialize(order_id:)
      @order_id = order_id
      @occurred_at = Time.now.freeze
    end
  end
end
```

- **Modeling choice:** Domain event — record of something that happened in the domain.
- **Suggested home:** `lib/orders/order_created_event.rb`

## JSON Mapping (Machine Readable)

```json
{
  "aggregates": [
    {
      "name": "Order",
      "model": "Order",
      "repository": "OrderRepository",
      "services": ["OrderCreator", "OrderCanceler"],
      "events": ["order.created", "order.canceled"],
      "owner": "team-orders"
    }
  ],
  "bounded_contexts": [
    {"name": "Orders", "path": "lib/orders/*", "owner": "team-orders"},
    {"name": "Billing", "path": "lib/billing/*", "owner": "team-billing"}
  ]
}
```
