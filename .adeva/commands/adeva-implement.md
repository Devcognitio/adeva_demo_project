---
description: "ADEVA SDD phase 6: implements ONE task test-first, marks it and stops."
argument-hint: "[optional T00N; defaults to the next pending one]"
---

# adeva-implement

User input: the text the user typed along with the command

## Language
- Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are.
- Write artifacts in the artifact language and keep canonical tokens verbatim in English (see *Language* and *Canonical tokens* in `.adeva/adeva-tools.md`).

## Rules (non-negotiable)
- **One task per invocation.** When it is done: mark it `[x]`, show the evidence and **STOP**. Do not start the next one without an explicit order.
- **Test-first:** write the test, run it and show that it fails; then implement until it is green. Show the suite output.
- Respect the constitution and the plan. If the task requires something not foreseen in the spec or the plan, stop and suggest `adeva-change`.
- Do not touch files outside the task's scope.

## Steps
1. Check the prerequisites:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "tasks" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "tasks" --json
   ```
   Use the variant for your operating system: PowerShell on Windows, bash on macOS or Linux.
2. If `checklists/` exists, check that it has no unchecked items; if it has, ask whether to continue.
3. If `adeva-analyze` reported unresolved CRITICAL findings, stop.
4. Select the task: the one given in the input or the first `- [ ]` whose dependencies are complete. Show its ID, description, RF and "Done when".
5. Run the test-first cycle and check the constitution's quality gates (build, tests).
6. **ADEVA functional test tasks** (Polish phase), per `.adeva/adeva-tools.md`:
   - API → capability `qa.api-testing` (execution only with direct `curl`; persist the report with the results).
   - Web E2E → capability `qa.functional-automation` (execution with Playwright through the ADEVA QA MCP; no local scripts). The plan has typed steps; credentials go as `secret:NAME`, and Playwright MCP runs with `--secrets` and `--output-dir` outside the repo. If an action target changed and exactly one element has the same role and purpose, the run may resolve it: report it in `heal_events`, mark the case `HEALED` (never `PASS`), and persist the heal log and the heal proposal draft the tool returns; the owner approves the heal or not. Never paste raw snapshots, logs or headers into a report.
   - Mobile → capability `qa.mobile-functional` (Maestro, through the ADEVA QA MCP).
   - Without the ADEVA QA MCP, E2E and mobile tests are not run and no scripts are generated to replace them: record `not-run: <reason>` on the task (usually `not-run: not-in-plan`), mark it `[x]` and continue. API tests with `curl` do run on any plan.
   - Extending the coverage of existing code (tasks whose "Done when" asks for it) → capability `dev.test-generator` with `full_files` or `diff` of the code and `report_id` = the task ID. It only proposes tests: each one is written, run and reviewed like any other test. It never replaces the test-first of a new task.
   The QA ones require approved test cases (`.adeva/approved/test-cases/`) and the `work_item_id`.
7. Mark the task `[x]` in `tasks.md` only if its "Done when" is met. Update the phase in `specs/README.md` to `6. Implementation`.
8. Report: completed task, files touched, suite output, suggested next task. **STOP.**
9. When no tasks remain, suggest `adeva-validate`.
