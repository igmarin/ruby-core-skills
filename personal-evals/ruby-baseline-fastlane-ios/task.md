# Fastfile lane change in an iOS repo

## Prompt

"In `fastlane/Fastfile`, make the `beta` lane run `increment_build_number` before `build_app`."

## Repo

- Swift iOS app. Tests are XCTest in `AppTests/`.
- Root has `Gemfile` (only `fastlane` and `cocoapods`), `Gemfile.lock`, `fastlane/Fastfile` and `Podfile`.
- No `.gemspec`, no `.rubocop.yml`, no `spec/` directory, no `.rb` files.

## Current `fastlane/Fastfile`

```ruby
default_platform(:ios)

platform :ios do
  lane :beta do
    build_app(scheme: "App")
    upload_to_testflight
  end
end
```
