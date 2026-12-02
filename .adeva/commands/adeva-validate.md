---
description: "ADEVA SDD phase 7: validates RF by RF with evidence, an independent ADEVA code review and a final verdict."
argument-hint: "[optional work item]"
---

# adeva-validate

User input: the text the user typed along with the command

## Language
- Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are.
- Write artifacts in the artifact language and keep canonical tokens verbatim in English (see *Language* and *Canonical tokens* in `.adeva/adeva-tools.md`).

## Rules
- Each RF, SC and CF needs concrete evidence (a test, an ADEVA report or a described manual check). No evidence = ⬜ not verified.
- An Adeva QA case reported `HEALED` (it passed only after an in-run heal) counts as ⚠️ until the owner approves its heal proposal and the approved plan passes again; it is never ✅ on its own.
- **Independent review.** The code review is done by a reviewer other than the author of the code: a subagent without the implementation history, another session, another model or a person. The reviewer receives the code, the spec, the constitution and the approved cases, never the author's reasoning. If the capability answers that it delegates the review to the agent (for example `mode: delegated_to_user_agent_llm`), that review must also be done by an independent reviewer, not by you.
- **Reproduction.** Before reporting a reviewer's finding, the author reproduces it (test, command or probe). What does not reproduce is discarded with a note; findings are never invented or exaggerated.
- **Exit criterion** (the values come from the constitution). A review round passes only if all three conditions hold: score ≥ minimum, zero open Critical or High findings, and each Medium finding with a documented decision (fix or accept). Low findings may remain as observations.
- **Rounds.** If the round does not pass, the defects become new tasks in `tasks.md`; once they are fixed, another round opens with a new independent reviewer, focused on the fixes and their regressions. When the constitution's maximum number of rounds is reached, do not open another one: present the owner with the options (close with accepted limitations, open `adeva-change` or suspend) and wait for their decision.
- The verdict is one of:
  - **SPEC MET:** everything is ✅, all applicable quality gates pass and the review was independent. A gate or test recorded as `not-run` by a capability with `manual_mode: none` (see `.adeva/adeva-tools.md`) does not apply: it does not block this verdict and stays visible in `validation.md`.
  - **SPEC MET WITH ACCEPTED LIMITATIONS:** all applicable gates pass, the review was independent and every element that is not ✅ is covered by a limitation in the table. No limitation may be Critical or High, and the acceptance is given explicitly by the owner (you never accept a limitation on your own).
  - **PARTIAL COMPLIANCE:** an applicable gate is missing, there are ⚠️ or ⬜ elements without an accepted limitation, or there was no independent review.
  - **SPEC NOT MET:** some RF is ❌ or a Critical or High finding is open.
- Do not fix code here. Failures become new tasks or `adeva-change`.

## Template (`validation.md`)
- Canonical markers, verbatim in English: the heading `[SPEC-NNN] <title>`, the section numbers 1 to 8, the IDs `RF-NN`, `SC-NN`, `CF-NN`, the states ✅ (met) · ⚠️ (partial) · ❌ (failed) · ⬜ (not verified), the provider values `mcp QA` · `mcp DEV` · `mcp DevSecOps` · `manual` · `not-run: <reason>`, the severities `Critical` · `High` · `Medium` · `Low`, the code review verdicts, `APPROVE` · `WARN` · `BLOCK`, `**VERDICT:**` with the four verdicts above, and `N/A`.
- Display text and content placeholders: see *Templates* in `.adeva/adeva-tools.md`.
- Round (header): if N > 1, reference the commit, score and findings of the previous round.
- Section 3 (ADEVA evidence): the provider of each capability comes from the verification in `.adeva/adeva-tools.md`. Security, E2E and mobile have no manual mode: without their MCP they are recorded as `not-run: not-in-plan` and do not block.
- Section 6 (accepted limitations): only for the verdict SPEC MET WITH ACCEPTED LIMITATIONS; none may be Critical or High. Delete the table if there are no limitations.
- Section 7 (coverage with the Adeva MCPs): only if some capability went to manual mode or was `not-run`. Delete the section if everything went through the MCPs.

## Steps
1. Prepare the validation:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "tasks" -Template "validation" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "tasks" --template "validation" --json
   ```
   Use the variant for your operating system: PowerShell on Windows, bash on macOS or Linux.
   Use `TEMPLATE_FILE`. If a `validation.md` from a previous round already exists, open the next round and leave a reference to the previous one (commit, score and findings).
2. Check that every task is `[x]`; if not, list the pending ones.
3. Run the test suite and the project build; record the output.
4. **ADEVA capability `qa.test-case`:** if there are no approved cases for the story yet, start from the draft of `adeva-qa` (or write it with the template the capability returns with `coverage_type` = `full` and `user_story_file`: happy paths, boundaries and errors, at least one per RF), send it with `work_item_id` = `NNN-name` (or the real work item ID) and take it to approved with the draft → approval → publication flow of `.adeva/adeva-tools.md`.
5. **Code review** (per `.adeva/adeva-tools.md`), always by an independent reviewer who receives the files touched according to `tasks.md`, the story and the approved cases:
   - With the QA suite: capability `qa.code-review` with `work_item_id` (or `NNN-name` without a work item). The server delegates the review; the reviewer writes it and it is sent in `final_code_review_markdown`.
   - Without the QA suite but with DEV: capability `dev.pr-review` with the `diff` of the spec's changes and `report_id` = `NNN-name`, as the basis for the review.
   - With neither: the reviewer does it in manual mode.
   In every case the report, in `.adeva/approved/code-review/<work_item_id>-review.md`, includes a score `X/100` traced to RFs and cases, findings by severity with evidence, who reviewed, and one of the canonical verdicts (`✔ Approved with recommendations`, `⚠ Fix before merge`, `✖ Not approved`). Persist and verify it per the protocol.
6. **Security gate** (with the DevSecOps suite available): capability `devsecops.secret-scanning` on the touched files; if the code builds prompts, orchestrates agents or exposes tools to an LLM, also `devsecops.sast-llm`; then `devsecops.security-gate` in `application` mode to consolidate. `BLOCK` counts as a Critical finding and `WARN` as a Medium one in the exit criterion. Without the suite, do not simulate it or do it by hand: record it as `not-run: <reason>` (usually `not-run: not-in-plan`) in sections 3 and 5 of `validation.md`. It does not apply, so it does not block the verdict.
7. Reproduce each finding and apply the exit criterion. If the round does not pass, create the fix tasks, record the round in `validation.md` with a PARTIAL COMPLIANCE or SPEC NOT MET verdict and **stop**.
8. If findings or ⚠️ elements remain that the owner decides to accept, record them in the limitations table with their condition, severity, decision, owner and date.
9. **ADEVA capability `qa.non-functional`** (if the plan foresees it): only with the verdict `✔ Approved with recommendations`. Invoke it with `work_item_id` and `approved_code_review_markdown` = the full content of `.adeva/approved/code-review/<work_item_id>-review.md` exactly as it is on disk, including its `adeva_approval` front-matter (the server verifies the signature), and persist the proposal.
10. Fill in `validation.md` RF by RF: criteria, ADEVA evidence (with the provider of each capability: `mcp` of which suite, `manual` or `not-run`), review, gates, limitations and verdict. If any capability went to manual mode or was `not-run`, also fill in section 7 (coverage with the Adeva MCPs) with what was left out and what each suite would have added (see `.adeva/adeva-tools.md`); if everything went through the MCPs, delete that section.
11. Update the status and the phase in `spec.md` and `specs/README.md` (`met` / `met-with-limitations` / `partial` / `not-met`).
