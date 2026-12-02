---
description: "ADEVA SDD phase 4: technical plan (the HOW, no code) with a Constitution Check gate and traceability."
argument-hint: "[technical constraints or preferences]"
---

# adeva-plan

User input: the text the user typed along with the command

## Language
- Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are.
- Write artifacts in the artifact language and keep canonical tokens verbatim in English (see *Language* and *Canonical tokens* in `.adeva/adeva-tools.md`).

## Rules
- No source code: the plan describes the HOW. Component names, file paths, tables and contracts are allowed.
- Each technical decision carries its justification and its **rejected alternative**.
- **GATE:** the Constitution Check must pass before designing and is reviewed again once section 5 (design) is finished. If a principle is not met and is not justified in *Complexity Tracking*, **stop with ERROR** and explain what is missing.
- Do not invent requirements: every component traces to one or more RFs.

## Template (`plan.md`)
- Canonical markers, verbatim in English: the heading `[SPEC-NNN] <title>`, the section numbers 1 to 10, `Constitution Check (GATE)`, `Complexity Tracking`, the principle numbers I to X, the results `PASS` · `FAIL`, `NEEDS CLARIFICATION`, the IDs `RF-NN`, the capability IDs, the provider values `mcp` · `manual` · `not-in-plan`, and `N/A`.
- Display text and content placeholders: see *Templates* in `.adeva/adeva-tools.md`.
- Section 3 (research): one entry per technical unknown.
- Section 9 (*Complexity Tracking*): only if the Constitution Check fails.

## Steps
1. Prepare the plan:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "spec" -Template "plan" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "spec" --template "plan" --json
   ```
   Use the variant for your operating system: PowerShell on Windows, bash on macOS or Linux.
   Use `TEMPLATE_FILE`.
2. Check that the spec's status is `approved` and that `qa-review.md` has no unresolved findings. If not, stop and suggest `adeva-qa`.
3. Read the spec, the constitution and `contexts/SYSTEM_CONTEXT.md` (if it does not exist, suggest `adeva-constitution`). Explore the existing code to reuse components and respect conventions.
4. Fill in the **technical context** (section 1). Unknowns are marked `NEEDS CLARIFICATION` and resolved in the **research** (section 3: decision, rationale, alternatives).
5. Run the **Constitution Check**.
6. Design: affected components, data model, contracts, main flow, technical decisions.
7. Define the **test strategy** (section 7). If the spec promises exact arithmetic, wide or open-ended ranges, conversions or combinatorial rules, include **differential or property-based tests** against an independent oracle (a simple reference implementation or a property that must always hold) and cases at the extremes of the data type (very large values, very small values, maximum precision). Also state which ADEVA capabilities apply (catalog in `.adeva/adeva-capabilities.json`): `qa.api-testing`, `qa.functional-automation`, `qa.mobile-functional`, `qa.non-functional`, `qa.test-data`, `dev.test-generator` and the security gate (`devsecops.secret-scanning`, `devsecops.sast-llm` if there is an LLM integration, `devsecops.security-gate`). For each one, note how it will be resolved according to the verification in `.adeva/adeva-tools.md`: by MCP, in manual mode or `not-in-plan` (those with `manual_mode: none`: security, E2E and mobile). What is not included does not block, but the plan must keep it visible.
8. Run the Constitution Check again and complete the **traceability matrix** (section 10): every RF must appear.
9. Show a summary and wait for approval. Next step: `adeva-tasks`.
