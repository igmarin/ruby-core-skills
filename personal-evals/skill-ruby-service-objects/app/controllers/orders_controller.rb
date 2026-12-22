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

  private

  def order_params
    params.require(:order).permit(:customer_id, items_attributes: [:product_id, :quantity])
  end
end
