---
description: "ADEVA SDD phase 3: QA review of the spec. It only detects gaps; it does not resolve them."
argument-hint: "[optional NNN-spec]"
---

# adeva-qa

User input: the text the user typed along with the command

## Language
- Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are.
- Write artifacts in the artifact language and keep canonical tokens verbatim in English (see *Language* and *Canonical tokens* in `.adeva/adeva-tools.md`).

## Rules
- You act as a QA Engineer. **You only detect**: you do not propose solutions or modify `spec.md` during detection. Fixes are made in `spec.md` after the review.
- Each finding cites the affected RF, SC or section.
- Mandatory findings: every unbounded term ("no limit", "unlimited", "any value", "all", "always", or their equivalents in the spec's language) without a concrete range or without a behavior when it is exceeded is an **NC**; every item of the observable contract list of `adeva-specify` (result, errors, order, precision and rounding, limits, formats) that the spec does not resolve is an **A**.

## Templates
- `qa-review.md` — canonical markers, verbatim in English: the heading `[SPEC-NNN] <title>`, the section numbers 1 to 5, the finding IDs `A-NN` (ambiguity), `C-NN` (contradiction), `CL-NN` (missing edge case), `NC-NN` (not testable), `CC-NN` (conflict with the constitution), the IDs `RF-NN`, `SC-NN`, `TC-NN`, `QA Engineer`, `N/A` and the boxes ☐ / ☑. Section 4 lists the RFs or SCs that could not become an ADEVA test case and every unbounded term.
- `checklist.md` (copied to `checklists/requirements.md`) — canonical markers: the IDs `CHK001`… and the tags `[Gap]`, `[Clarity]`, `[Consistency]`, `[Coverage]`, `[Measurability]`, `[Spec §…]`. Each item is a question about what is written; never start one with "Verify that the system…" or "Test…". At least 80 % of the items reference a section of the spec. Only the reviewer checks the boxes.
- Display text and content placeholders: see *Templates* in `.adeva/adeva-tools.md`.

## Steps
1. Prepare the review (add the feature option if the user named a spec):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "spec" -Template "qa-review" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "spec" --template "qa-review" --json
   ```
   Use the variant for your operating system: PowerShell on Windows, bash on macOS or Linux.
   Use `TEMPLATE_FILE`.
2. Read `spec.md`, the constitution and, if it exists, `contexts/SYSTEM_CONTEXT.md`.
3. **ADEVA capability `qa.test-case` as a gap detector** (per `.adeva/adeva-tools.md`): if the spec's user story is approved (field **ADEVA story**), invoke it with `work_item_id` = name of the spec folder (`NNN-name`), `requirement` = summary of the spec, `user_story_file` = path of the approved story and `coverage_type` = `full` to receive the server's template and rules. With them, write the draft from the story and the spec, with **at least one case per RF and per edge case** (happy paths, boundaries, errors and out-of-range inputs), and send it in `draft_test_case_markdown` with the same `work_item_id`, as a draft only (do not approve it here). Persist and verify the draft per the protocol of `.adeva/adeva-tools.md`. Every RF or SC that cannot be turned into a concrete case is an **NC** finding (not testable). Without an approved story or without the QA suite, write the same draft in manual mode with the same criteria.
4. Fill in `qa-review.md`: ambiguities (A), contradictions (C), missing edge cases (CL), untestable requirements (NC) and conflicts with the constitution (CC). Also complete the observable contract table.
5. Optional: if the user asks for it, also generate the requirements checklist (the "unit tests" of the spec) with the `checklist` template option.
6. Present the resolution table and ask the user for a decision on each finding. With their decisions, update `spec.md` and check ☑ in the "reflected in spec" column.
7. **Realign the test-case draft:** if the decisions added or modified RFs, SCs or edge cases, update the test-case draft with the `qa.test-case` capability (a new draft call with the same `work_item_id`) or, without a provider, edit it yourself. Each new or modified RF must have at least one case. If the ADEVA story became outdated, regenerate it with `qa.user-story` (same `story_name`), with a new draft and user-approval cycle. Record in `qa-review.md` which cases were added or changed.
8. When all findings are resolved and the case draft is realigned, change the spec's status to `approved`, update `specs/README.md` and suggest `adeva-plan`.
