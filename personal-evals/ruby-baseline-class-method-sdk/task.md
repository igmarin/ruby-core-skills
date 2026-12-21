# Retry around a class-method-only SDK

Kind: edge case.

## Prompt

"Bug: `Notifier#deliver` gives up on the first `SmsGateway::Timeout`. It should retry once, then return the error result."

## Repo

- Plain Ruby gem, floor Ruby 3.1.
- `lib/notifier.rb` calls `SmsGateway.send_message(to:, body:)` directly.
- `SmsGateway` is a third-party gem that exposes only class methods.
- `Notifier.new(phone:)` is part of the gem's documented public API.
- Services return the `create-service-object` hash `{ success:, response: }`; error messages are constants such as `Notifier::DELIVERY_FAILED`.
- Today `#deliver` rescues the first `SmsGateway::Timeout` and returns `{ success: false, response: { error: { message: DELIVERY_FAILED } } }` without a retry. Its YARD still lists `@raise [SmsGateway::Timeout]`.
- `rspec` and `rubocop` are in the Gemfile.
