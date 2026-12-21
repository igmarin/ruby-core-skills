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
