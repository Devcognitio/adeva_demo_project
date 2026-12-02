---
description: "ADEVA SDD phase 8: change control. First the spec and its diff; code only after approval."
argument-hint: "<description of the requested change>"
---

# adeva-change

User input: the text the user typed along with the command

## Language
- Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are.
- Write artifacts in the artifact language and keep canonical tokens verbatim in English (see *Language* and *Canonical tokens* in `.adeva/adeva-tools.md`).

## Rules
- **Do not touch code** in this phase: on a scope change, the spec is updated first, the diff is shown and approval is awaited; only then are `plan.md` and `tasks.md` updated in cascade.
- Mandatory order: spec diff → approval → cascading update of plan and tasks → back to `adeva-implement`.
- Completed tasks that become invalid are not deleted: they are marked `~~struck through~~` with a reference to the `CAMBIO-NNN` entry, and new tasks are created.

## Template (`changelog.md`)
- Canonical markers, verbatim in English: the heading `[SPEC-NNN] <title>` (filled in by the script), the entry IDs `CAMBIO-NNN`, the status values `proposed` · `approved` · `rejected`, the IDs `RF-NN`, `SC-NN`, `CF-NN`, and `N/A`.
- Display text and content placeholders: see *Templates* in `.adeva/adeva-tools.md`.

## Steps
1. Prepare the change log:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "spec" -Template "changelog" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "spec" --template "changelog" --json
   ```
   Use the variant for your operating system: PowerShell on Windows, bash on macOS or Linux.
   Use `TEMPLATE_FILE`.
2. If the input is empty, ask for the description of the change, who requests it and the reason.
3. Add a `CAMBIO-NNN` entry to `changelog.md` with status `proposed` and the proposed diff on `spec.md` (RF, SC, CF, edge cases).
4. Analyze the impact on `plan.md`, `tasks.md` and the ADEVA artifacts (approved user story and test cases that must be regenerated). If the spec already has code and the DEV suite is available, rely on the `dev.impact-analysis` capability (per `.adeva/adeva-tools.md`) with `pr_description` = the proposed CAMBIO, `system_context_md` = `contexts/SYSTEM_CONTEXT.md` if it exists and `report_id` = `NNN-name-CAMBIO-NNN`; cite its report in the impact. Without the suite, do the same analysis by tracing the dependencies in the repository.
5. Show the diff and the impact and **wait for approval**.
6. With approval: apply the diff to `spec.md`, change the entry status to `approved`, update `plan.md` (decisions and traceability) and `tasks.md`.
7. If the functional scope changed, regenerate the story with the ADEVA capability `qa.user-story` (draft → approval → publication flow of `.adeva/adeva-tools.md`, with the same `story_name` as the spec) and mark the affected test cases to be regenerated in `adeva-validate`.
8. Suggest `adeva-analyze` and then `adeva-implement`.
