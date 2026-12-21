---
name: model-domain
license: MIT
description: Use when deciding how to model Ruby domain concepts (entities, value objects, aggregates, services, events), when business terms are fuzzy or overloaded, or when reviewing bounded-context leakage between modules.
metadata:
  version: 2.0.0
  user-invocable: "true"
---
# Model Domain

Model real domain pressure, not DDD vocabulary. Every pattern choice needs a reason: an invariant, an ownership boundary, or a real coordination need.

Pick one mode. Modeling output is a design, not code: no implementation, migrations or service bodies unless the user asks to build.

## Mode: Model (default)

| Concept | Ruby default | Avoid |
|---------|--------------|-------|
| Entity | Plain class when identity matters | Wrapper objects that add no meaning |
| Value object | `Data.define` (Ruby 3.2+) or a PORO; equality by value. `Data` is shallowly immutable, so dup and freeze mutable members | Logic in helpers or bare primitives |
| Aggregate root | The one class that guards an invariant and every change to it | The same invariant enforced from several entry points |
| Domain service | PORO for behavior that spans entities | Parking code on an arbitrary model |
| Application service | One use case; follows `create-service-object` | Fat controllers, callback chains |
| Repository | Only for a real persistence boundary | One repository per query |
| Domain event | Only when several consumers need it | Events for one local callback |

Order:

1. List concepts from the business language.
2. For each, name the invariant: what must stay true after any change, and what breaks under concurrent writes.
3. Name the aggregate entry point that guards it.
4. Keep behavior on the entity when it is cohesive. Extract a service only when behavior spans concepts.
5. Pick the simplest home that matches repo conventions.

Output one entry per concept: name, modeling choice, file path, invariant and owner, patterns to avoid, first behavior to test.

```text
Order | aggregate root | lib/orders/order.rb
Invariant: a cancelled order never becomes active; Order is the only entry point for status and line items.
Avoid: OrderService holding place/cancel; OrderRepository without a non-standard store.
First test: Order#cancel raises when already cancelled (spec/orders/order_spec.rb).
```

## Mode: Language

Use when terms are fuzzy, or one word means two things.

1. Collect nouns, states and events from the ticket, docs and code: `grep -rhE "^[[:space:]]*(class|module) [A-Z]" lib/ app/ --include="*.rb" | sort`.
2. Group synonyms. Flag overloaded words; they often mark two bounded contexts.
3. Pick one canonical business term per concept. Keep aliases only as migration notes.
4. Output one table: canonical term, aliases, definition, invariant, context, open question.
5. Recommend renames toward the canonical term, in small steps rather than one large PR. Rename code only when the user asks to build.

Example: `Customer`, `Client` and `Account` used interchangeably. `Customer` is canonical, `Client` is a legacy alias, and `Account` is split because it means login credentials in Auth and a billing record in Finance.

## Mode: Boundaries

Use when reviewing module or context boundaries.

1. Start from entry points: controllers, jobs, services, APIs.
2. Group flows by business capability, not by folder name.
3. Find leakage with search before reading code. Commands are in `references/boundaries.md`.
4. Decide which context owns each invariant, transition and side effect. Write it as: `Context X owns <capability>; Context Y must not <action>.`
5. Propose the smallest credible fix (rename, wrap, extract, emit an event) before any large reorganization.

Do not split a context unless the business boundary is explicit enough to name. A shared table does not prove a shared context. A large namespace is not automatically a context.

Finding format: severity, contexts involved, leaked term or ownership conflict, risk, smallest fix. Findings first, then open questions.

## On demand

- `references/boundaries.md`: leak search commands, ownership-direction table, Billing/Fleet example.
- `assets/examples.md`: value object, application service and event examples.
- `assets/modeling_template.md` and `assets/mapping_schema.json`: optional JSON mapping output.
