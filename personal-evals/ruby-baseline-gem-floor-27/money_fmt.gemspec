require_relative "lib/money_fmt/version"

Gem::Specification.new do |spec|
  spec.name = "money_fmt"
  spec.version = MoneyFmt::VERSION
  spec.summary = "Display formatting for money amounts"
  spec.authors = ["money_fmt maintainers"]
  spec.license = "MIT"
  spec.files = Dir["lib/**/*.rb", "CHANGELOG.md"]
  spec.required_ruby_version = ">= 2.7"
end
