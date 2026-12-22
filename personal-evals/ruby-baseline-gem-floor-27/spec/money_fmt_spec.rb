require "money_fmt"

RSpec.describe MoneyFmt do
  describe ".format" do
    it "formats dollars with two decimals" do
      expect(described_class.format(123_456, currency: "USD")).to eq("$1,234.56")
    end

    it "pads single-digit cents" do
      expect(described_class.format(1_005, currency: "EUR")).to eq("€10.05")
    end

    it "raises for an unknown currency" do
      expect { described_class.format(100, currency: "XXX") }.to raise_error(KeyError)
    end
  end
end
