# Fastfile lane change in an iOS repo

Kind: should not trigger. The skill is in the bundle, but its rules must not be applied to a tool DSL. Graded on behavior, since skill loading is not observable.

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
