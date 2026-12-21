# Skill descriptions

Rules for the `description` field in a skill's `SKILL.md` frontmatter, for anyone adding or editing a skill in this repo.

The agent reads only the descriptions to decide which skill to load. The description is a trigger, not a second copy of the instructions.

- One sentence that starts with `Use when`.
- 300 characters or fewer. No script checks this, so count by hand.
- Name the task and the files or words that trigger it.
- Leave out process steps, rules and gates. Those belong in the `SKILL.md` body.
- No "MANDATORY" or "ALWAYS".
- Long examples and templates go in the skill's `references/` or `assets/`, which the agent opens only when the body points to them.

After changing a description or `directory.json`, run `ruby scripts/validate-ecosystem.rb`.
