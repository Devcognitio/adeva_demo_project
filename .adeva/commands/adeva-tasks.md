---
description: "ADEVA SDD phase 5: breaks the plan down into micro-tasks of 20 to 30 minutes, traced to RFs."
argument-hint: "[order or scope preferences, e.g. MVP only]"
---

# adeva-tasks

User input: the text the user typed along with the command

## Language
- Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are.
- Write artifacts in the artifact language and keep canonical tokens verbatim in English (see *Language* and *Canonical tokens* in `.adeva/adeva-tools.md`).

## Rules
- Strict format: `- [ ] T001 [P] [US1] Description with exact path`, followed by `**RF:** … · **Done when:** …`.
  - Consecutive IDs `T001`, `T002`…
  - `[P]` (can run in parallel) only if it touches different files and does not depend on pending tasks.
  - `[USn]` (the story it serves) mandatory in the story phases; forbidden in Setup, Foundational and Polish.
- Each task takes between 20 and 30 minutes and its "Done when" is a binary, verifiable condition.
- Phases: Setup → Foundational (blocks the stories: no story starts until it is finished) → one phase per story in priority order → Polish and closing.
- Within each story: tests → models → services → interface.
- **"Done when" in test tasks:** state which tests must fail and which may already pass because of earlier tasks (incremental TDD). Example: "`test_x` and `test_y` fail; `test_z` already passes because of T005". A task whose tests all pass from the start provides no red → green cycle: merge it or explain what it verifies.
- Every RF appears in at least one task.
- **Every concrete value** listed in an SC, in the spec's edge cases or in the approved or draft test cases appears in at least one test task.
- If the plan foresees differential or property-based tests, there is at least one task for them, with the oracle and the volume in the "Done when".

## Template (`tasks.md`)
- Canonical markers, verbatim in English: the heading `[SPEC-NNN] <title>`, the task IDs `T001`…, `[P]`, `[USn]`, the boxes `[ ]` / `[x]`, `**RF:**`, `**Done when:**`, `US1`, `P1`, `MVP`, `N/A` and `not-run: not-in-plan`.
- Display text and content placeholders: see *Templates* in `.adeva/adeva-tools.md`.

## Steps
1. Prepare the tasks:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "plan" -Template "tasks" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "plan" --template "tasks" --json
   ```
   Use the variant for your operating system: PowerShell on Windows, bash on macOS or Linux.
   Use `TEMPLATE_FILE`.
2. Read `spec.md` and `plan.md` (test strategy and traceability).
3. Generate `tasks.md`.
4. **ADEVA capability `qa.test-data`** (per `.adeva/adeva-tools.md`): if the plan requires test data and `contexts/SYSTEM_CONTEXT.md` exists, include a foundational task to generate it. If the user asks for it now, invoke it only as a draft proposal; never run inserts or cleanups without explicit approval (manual approval mode).
5. Include in Polish the ADEVA functional test tasks foreseen in the plan.
6. **Coverage cross-check:** list each value from the SCs, the edge cases and the test cases, and the task that tests it. Add tasks for the missing ones before reporting and show the cross-check in the report.
7. Report: total tasks, tasks per story, parallelism opportunities, suggested MVP (US1) and next step: `adeva-analyze` (recommended) or `adeva-implement`.
