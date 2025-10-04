# Supermarket Checkout — Ruby (TDD)

Minimal solution for the supermarket checkout evaluation.
- Ruby (no Rails), RSpec
- Composable pricing rules (Open/Closed Principle)
- No DB, no coverage tools (kept intentionally simple)

## Quick start
```bash
bundle install
bundle exec rspec
```

## Public API
```ruby
co = Checkout.new(rules: rules, catalog: catalog)
co.scan("GR1")
total = co.total  # BigDecimal rounded to 2 decimals
```
