---
description: "ADEVA SDD phase 2: interviews and writes the spec (WHAT and WHY, RFs in EARS) and the ADEVA user story."
argument-hint: "<feature description> [work item]"
---

# adeva-specify

User input: the text the user typed along with the command

## Language
- Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are.
- Write artifacts in the artifact language and keep canonical tokens verbatim in English (see *Language* and *Canonical tokens* in `.adeva/adeva-tools.md`).

## Rules
- Only the WHAT and the WHY. Mentioning frameworks, languages, endpoints, tables, APIs or code structure is forbidden.
- Write for a business audience.
- RFs (functional requirements) in EARS syntax, numbered `RF-NN` and tagged with their story `[USn]`.
- Prioritized stories (P1 = MVP), each one testable and deliverable independently, with Given / When / Then scenarios.
- Success criteria `SC-NN`, measurable and technology-agnostic.
- **No open-ended promises.** Terms such as "no limit", "unlimited", "any value", "all" or "always" (or their equivalents in the artifact language) cannot stand alone in an RF or SC: each one comes with a concrete range or with the behavior defined when the limit is exceeded (for example, "up to 1,000,000; above that it is rejected with a message"). An unbounded promise can be neither tested nor met.
- At most 3 `[NEEDS CLARIFICATION: <question>]` markers, only for decisions with an impact on scope, security or experience. Everything else is resolved with reasonable assumptions documented in section 8.

## Template (`spec.md`)
- Canonical markers, verbatim in English: the first line `# [SPEC-NNN] <title>` (the scripts read it), the field labels `Work item`, `Status`, `Author`, `Created`, `Approved` and `ADEVA story`, the values `draft` and `pending`, the section numbers 1 to 10, the IDs `US<n>`, `P<n>`, `RF-NN`, `SC-NN`, `CF-NN`, the EARS pattern names, `[NEEDS CLARIFICATION: <question>]` and the `## Clarifications` heading.
- Display text and content placeholders: see *Templates* in `.adeva/adeva-tools.md`.
- User stories: "As <actor>, I want <capability>, so that <benefit>", with Given / When / Then scenarios, written in the artifact language.
- EARS patterns: keep the pattern name in English and write the sentence in the artifact language.
  - Ubiquitous: The system shall <action>.
  - Event-driven: When <event>, the system shall <action>.
  - State-driven: While <state>, the system shall <action>.
  - Unwanted behavior: If <error condition>, the system shall <action>.
  - Optional: Where <optional feature>, the system shall <action>.
- Section 6 (edge cases) includes the minimum and the maximum of each data item and what happens outside them. No "no limit" without a range or a defined behavior.

## Steps
1. If the input is empty, stop and ask for the description.
2. Generate a short name of 2 to 4 words in kebab-case and create the spec (only once per feature; the title in the artifact language):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/new-feature.ps1 -Name "<short-name>" -Title "<Title>" -WorkItem "<ID or N/A>" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/new-feature.sh --name "<short-name>" --title "<Title>" --work-item "<ID or N/A>" --json
   ```
   Use the variant for your operating system: PowerShell on Windows, bash on macOS or Linux.
   Use `SPEC_FILE` and `FEATURE_DIR` from the JSON output.
3. Read `.adeva/memory/constitution.md` and, if it exists, `contexts/SYSTEM_CONTEXT.md`.
4. **Interview:** ask at most 6 questions, **one at a time**, each with 2 to 4 options and your recommendation. Stop when the answers are enough. Before finishing, go through this **observable contract list** (in business language, no technology) and prioritize in your questions the highest-impact items that the description does not resolve:
   - **Result:** what the feature delivers and in what form or precision (for example, an amount with 2 decimals).
   - **Errors:** which inputs are rejected, how the user is warned and what the message says.
   - **Order:** if there are several invalid inputs or several rules at once, which one applies or is reported first.
   - **Precision and rounding:** where rounding happens (at each step or only at the end) and with which rule.
   - **Limits:** minimum and maximum of each data item, and what happens outside them (see the "No open-ended promises" rule).
   - **Letter case, formats and accepted types** of each text or numeric input.
   Whatever is not asked stays as an explicit assumption in section 8.
5. Fill in `spec.md` following the template's structure.
6. Self-check: are there implementation details? Is each RF testable and unambiguous? Does each story have scenarios? Is each item of the observable contract list covered by an RF, an assumption or the out-of-scope section? Is any unbounded term left? Fix it before showing the spec.
7. **ADEVA capability `qa.user-story`** (per `.adeva/adeva-tools.md`): invoke it with `requirement` = summary of the spec, `acceptance_criteria` = scenarios and RFs, `story_name` = name of the spec folder (`NNN-name`; do not ask the user for the name, just tell them), and follow the draft → approval → publication flow and the persistence protocol of `.adeva/adeva-tools.md`. Record the path in the spec's **ADEVA story** field. Without an ADEVA provider: leave the field as `pending`.
8. Report the spec path, the pending markers and the next step: `adeva-clarify` if there are markers, otherwise `adeva-qa`.
