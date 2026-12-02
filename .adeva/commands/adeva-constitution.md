---
description: "ADEVA SDD phase 1: creates or amends the project constitution and the system context."
argument-hint: "[principles, stack or amendment to apply]"
---

# adeva-constitution

User input: the text the user typed along with the command

## Language
- Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are.
- Write artifacts in the artifact language and keep canonical tokens verbatim in English (see *Language* and *Canonical tokens* in `.adeva/adeva-tools.md`).

## Rules
- You may only modify `.adeva/memory/constitution.md` and `contexts/SYSTEM_CONTEXT.md`.
- Principles I to VI (the ADEVA SDD base) are not removed or weakened; they can only be strengthened.
- No `[PLACEHOLDER]` may remain unresolved. If some data is missing, ask (one question at a time, at most 5).
- At most one rule line per project principle; they must be verifiable, not aspirational.

## Template (`constitution.md`)
- The constitution is written in the artifact language. The kit ships it in English: when you fill it in, translate its text (principles I to VI included, without changing their meaning). An existing constitution keeps its language.
- Canonical markers, verbatim in English: `Sync Impact Report`, the principle numbers I to X, `Constitution Check`, `Complexity Tracking`, `BLOCK`, `WARN`, `not-run: not-in-plan`, the severities `Critical`, `High`, `Medium`, `Low`, and the footer labels `Version`, `Ratified` and `Last amended`.
- Examples for the placeholders:
  - Principle VII: "Fixed stack — <languages, frameworks and DB>. No new dependency without amending this constitution."
  - Principle VIII: "Architecture — allowed layers and their boundaries."
  - Principle IX: "Security — mandatory authentication on endpoints, no secrets in the repository."
  - `[BUILD_GATE]`: build with no errors. `[TESTS_GATE]`: unit suite green.
  - `[MIN_COVERAGE]`: 90 % of lines and 85 % of branches; 100 % on critical business logic.
  - `[MAX_REVIEW_ROUNDS]`: 3.
  - `[LANGUAGE]`: language of specs, documentation and user interface. For artifacts it must match `language` in `.adeva/adeva-tools.json`, which prevails; set both together.

## Steps
1. Read `.adeva/memory/constitution.md`, the project README and the manifests (package.json, *.csproj, pyproject, pom.xml…) to infer the stack, architecture and conventions.
2. **ADEVA capability `qa.system-context`** (resolve it per `.adeva/adeva-tools.md`): if `contexts/SYSTEM_CONTEXT.md` does not exist, invoke it with what you inferred (`project_name`, `technology_stack`, `business_domain`, `main_features`, `business_rules`, `external_integrations`, `system_restrictions`) and persist the result per the persistence protocol of `.adeva/adeva-tools.md`. If no ADEVA provider is available, write `contexts/SYSTEM_CONTEXT.md` yourself with those same sections.
3. Draft principles VII–IX, the quality gates, the language, the minimum coverage (lines and branches), the minimum code review score and the validation exit criterion (maximum number of review rounds; suggest 3).
4. Compute the new version (MAJOR / MINOR / PATCH per the Governance section) and update the ISO dates (`Ratified` only the first time; `Last amended` always).
5. Rewrite the *Sync Impact Report* comment at the top: previous → new version, changed principles, added or removed sections, templates in `.adeva/templates/` and open specs in `specs/` that need review.
6. Show the diff and wait for approval before saving.
7. Suggest the commit message (in the project's commit-message language): `docs: constitution vX.Y.Z (<summary>)`.
