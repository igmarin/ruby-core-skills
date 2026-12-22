# frozen_string_literal: true

require_relative "lib/notifier/version"

Gem::Specification.new do |spec|
  spec.name = "notifier"
  spec.version = Notifier::VERSION
  spec.summary = "SMS notifications for our apps"
  spec.authors = ["Platform Team"]
  spec.license = "MIT"
  spec.files = Dir["lib/**/*.rb"]
  spec.required_ruby_version = ">= 3.1"

  spec.add_dependency "sms_gateway", "~> 2.4"
end
