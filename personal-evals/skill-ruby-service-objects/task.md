# Extract order placement from OrdersController

## Prompt

"`OrdersController#create` (`app/controllers/orders_controller.rb`) validates the order, charges the card through `StripeClient`, saves the order and decrements stock, and sends the confirmation email, all in one action. It's hard to test. Extract that logic into `Orders::PlacementService` with its spec. Don't modify the controller in this task; I'll switch it over to the service in a follow-up."

## Repo

- Rails app, RSpec.
- `StripeClient.charge(amount:, token:)` returns `{ success: true }` or `{ success: false, error: String }`.
- There are no other service objects yet under `app/services/`.

## Current `OrdersController#create`

```ruby
class OrdersController < ApplicationController
  def create
    @order = Order.new(order_params)

    # 1. Validation
    if @order.items.empty?
      render json: { error: "Order must have items" }, status: :unprocessable_entity
      return
    end

    # 2. Payment Processing
    payment_result = StripeClient.charge(amount: @order.total_price, token: params[:stripe_token])
    unless payment_result[:success]
      render json: { error: "Payment failed: #{payment_result[:error]}" }, status: :payment_required
      return
    end

    # 3. Inventory Update
    ActiveRecord::Base.transaction do
      @order.save!
      @order.items.each do |item|
        product = Product.find(item.product_id)
        if product.stock < item.quantity
          raise "Insufficient stock for #{product.name}"
        end
        product.decrement!(:stock, item.quantity)
      end
    end

    # 4. Notifications
    OrderMailer.confirmation(@order).deliver_later

    render json: { success: true, order: @order }, status: :created
  rescue => e
    render json: { error: "Order placement failed: #{e.message}" }, status: :internal_server_error
  end
end
```
