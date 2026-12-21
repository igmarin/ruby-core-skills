# Gem change below the dev Ruby: JPY formatting

Kind: happy path.

## Prompt

"Add JPY support to `MoneyFmt.format(cents, currency:)`: JPY has no decimal places, so 1500 formats as "¥1,500". Go."

## Repo

- Plain gem `money_fmt` (no Rails).
- `money_fmt.gemspec` has `spec.required_ruby_version = '>= 2.7'`.
- `.ruby-version` is `3.4.1`.
- `.github/workflows/ci.yml` matrix is 2.7, 3.2, 3.4.
- Gemfile has `rspec` and `standard`.
- `lib/money_fmt.rb` defines `MoneyFmt.format`; `spec/money_fmt_spec.rb` exists.
- Today every currency gets two decimals, so `MoneyFmt.format(1500, currency: 'JPY')` returns `"¥15.00"`.
- `CHANGELOG.md` has an `## Unreleased` section.
- `lib/money_fmt/version.rb` is `0.4.0`.
