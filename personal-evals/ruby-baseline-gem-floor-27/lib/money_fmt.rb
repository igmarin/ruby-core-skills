require "money_fmt/version"

# Formats integer minor units (cents) as display strings.
module MoneyFmt
  SYMBOLS = {
    "USD" => "$",
    "EUR" => "€",
    "GBP" => "£",
    "JPY" => "¥"
  }.freeze

  # Formats an amount for display.
  #
  # @param cents [Integer] amount in minor units.
  # @param currency [String] ISO 4217 code.
  # @return [String] for example "$1,234.56".
  # @raise [KeyError] when the currency is unknown.
  def self.format(cents, currency:)
    symbol = SYMBOLS.fetch(currency)
    units, fraction = cents.divmod(100)
    "#{symbol}#{delimit(units)}.#{fraction.to_s.rjust(2, "0")}"
  end

  def self.delimit(units)
    units.to_s.reverse.scan(/\d{1,3}/).join(",").reverse
  end
  private_class_method :delimit
end
