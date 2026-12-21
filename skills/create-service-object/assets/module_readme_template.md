# Module README Template

Each service module under `services/<module_name>/` has a `README.md` in this shape, with one section per service. Single-service modules get one too.

```markdown
# <ModuleName> Services

Brief paragraph: what business capability this module covers.

## <ServiceName>

**Purpose:** one-line summary.

**Inputs:** `params [Hash]` with `:key1`, `:key2`, ...

**Success:** `{ success: true, response: { <domain_key>: <value> } }`

**Failure:** `{ success: false, response: { error: { message: String } } }`

**Raises:** `SomeError` when ..., `OtherError` when ... (internally rescued unless noted).
```

## Notes

- Keep response shapes consistent with the result contract in `SKILL.md`.
- List exception classes even when rescued internally — readers need the full surface.
- For class-only services (e.g. validators), document the actual return type (`nil` / error string) instead of the success/failure hash if that's what the class returns.
