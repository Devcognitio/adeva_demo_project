---
description: "ADEVA SDD phase 5b: consistency analysis across spec, plan and tasks. Read-only."
argument-hint: "[optional focus]"
---

# adeva-analyze

User input: the text the user typed along with the command

## Language
- Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are.
- Write artifacts in the artifact language and keep canonical tokens verbatim in English (see *Language* and *Canonical tokens* in `.adeva/adeva-tools.md`).

## Rules
- **Read-only**: do not modify any file. Offer the fixes and wait for approval.
- A conflict with the constitution is always **CRITICAL** and blocks `adeva-implement`.
- At most 50 findings; group the rest in a summary.

## Steps
1. Check the prerequisites:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "tasks" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "tasks" --json
   ```
   Use the variant for your operating system: PowerShell on Windows, bash on macOS or Linux.
2. Read the constitution, `spec.md`, `qa-review.md`, `plan.md` and `tasks.md`.
3. Detect:
   - **Duplication:** near-identical requirements.
   - **Ambiguity:** adjectives without a metric (fast, secure, intuitive), unresolved markers.
   - **Underspecification:** RFs without a measurable outcome, tasks that reference undefined components.
   - **Constitution:** violations of any principle or quality gate.
   - **Coverage:** RFs without a task, tasks without an RF, RFs without a test planned in the plan, SCs with no way to be measured, SC values or edge cases without a test task, test "Done when" conditions that assume everything fails when an earlier task already satisfies it, and promises of exactness or open-ended ranges without a differential or property-based test.
   - **Inconsistency:** different terminology for the same thing, task order that contradicts dependencies.
4. Assign a severity: CRITICAL, HIGH, MEDIUM or LOW.
5. Report in the chat:
   - Table `ID | Category | Severity | Location | Summary | Recommendation`.
   - Coverage table `RF | Has a task? | Task IDs | Has a test?`.
   - Metrics: total RFs, total tasks, % coverage, count per severity.
6. If there are CRITICAL findings, recommend fixing them before implementing. Ask whether the user wants you to propose the concrete edits.
