---
description: "ADEVA SDD phase 2b: reduces the spec's ambiguity with up to 5 questions, one at a time."
argument-hint: "[optional focus]"
---

# adeva-clarify

User input: the text the user typed along with the command

## Language
- Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are.
- Write artifacts in the artifact language and keep canonical tokens verbatim in English (see *Language* and *Canonical tokens* in `.adeva/adeva-tools.md`).

## Rules
- At most 5 questions per session, **one at a time**. Each one with 2 to 5 options (a table with your recommendation first) or a short answer of 5 words or fewer.
- Ask only what changes the scope, the data model, the experience or the tests. No cosmetic preferences.
- Do not add implementation details to the spec.

## Steps
1. Check the prerequisites:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "spec" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "spec" --json
   ```
   Use the variant for your operating system: PowerShell on Windows, bash on macOS or Linux.
2. Read `spec.md` and classify the coverage of these categories as Clear / Partial / Missing: scope and out of scope, actors and permissions, data model and lifecycle, flows and states, edge cases and errors, observable contract (result, messages, validation order, precision and rounding, minimum and maximum limits; no "no limit" without a range), non-functional requirements (performance, security, availability), external integrations, constraints, terminology, completion criteria.
3. Prioritize the `[NEEDS CLARIFICATION]` markers and then the Missing/Partial categories with the highest impact.
4. After each answer:
   - Record it under `## Clarifications` → `### Session YYYY-MM-DD` as `- Q: <question> → A: <answer>`. `## Clarifications`, `### Session`, `Q:` and `A:` are canonical markers (verbatim, in English); the question and the answer are written in the artifact language.
   - Integrate the decision into the corresponding section (RF, entities, edge cases, SC) and remove the resolved marker.
   - Save the spec.
5. Finish when no critical ambiguities remain, the user says they are done, or 5 questions have been asked.
6. Report: questions asked, sections modified, coverage table and next step (`adeva-qa`).
