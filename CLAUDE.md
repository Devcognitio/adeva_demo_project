<!-- ADEVA-SDD START -->
## ADEVA SDD

This project uses **ADEVA SDD** (Devco's Spec-Driven Development). Rules for any AI agent:

- Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are. Artifacts are written in the artifact language and canonical tokens stay in English (see *Language* in `.adeva/adeva-tools.md`).
- Nothing is coded without an approved `spec.md`, `plan.md` and `tasks.md` in `specs/NNN-name/`. The constitution `.adeva/memory/constitution.md` prevails over everything.
- Flow: constitution → specify → clarify → qa → plan → tasks → analyze → implement (one task at a time) → validate; scope changes go through change.
- When the user asks for a phase (for example "`/adeva-specify` …" or "adeva specify …"), open `.adeva/commands/adeva-<phase>.md` and follow it to the letter, even if your agent has no such command registered.
- ADEVA tools (QA, DEV and DevSecOps suites) are requested as capabilities and resolved per `.adeva/adeva-tools.md` (ADEVA CLI → MCP → manual). Before using them, check which Adeva MCPs are installed and available (`/adeva-tools` shows the status); without a suite, its capabilities run in manual mode or, if they have no manual equivalent (security, E2E and mobile), are recorded as `not-run` without blocking; a result is never invented.
- Implementation: test-first, one task, mark `[x]` and stop.

| Phase | Command | Instructions file |
| :--- | :--- | :--- |
| 0 Tools | `/adeva-tools` | `.adeva/commands/adeva-tools.md` |
| 1 Constitution | `/adeva-constitution` | `.adeva/commands/adeva-constitution.md` |
| 2 Spec | `/adeva-specify` | `.adeva/commands/adeva-specify.md` |
| 2b Clarify | `/adeva-clarify` | `.adeva/commands/adeva-clarify.md` |
| 3 QA | `/adeva-qa` | `.adeva/commands/adeva-qa.md` |
| 4 Plan | `/adeva-plan` | `.adeva/commands/adeva-plan.md` |
| 5 Tasks | `/adeva-tasks` | `.adeva/commands/adeva-tasks.md` |
| 5b Analyze | `/adeva-analyze` | `.adeva/commands/adeva-analyze.md` |
| 6 Implementation | `/adeva-implement` | `.adeva/commands/adeva-implement.md` |
| 7 Validation | `/adeva-validate` | `.adeva/commands/adeva-validate.md` |
| 8 Change | `/adeva-change` | `.adeva/commands/adeva-change.md` |
<!-- ADEVA-SDD END -->
