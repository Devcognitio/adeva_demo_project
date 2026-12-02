---
description: "ADEVA SDD phase 0: checks which Adeva MCPs (QA, DEV, DevSecOps) are installed and available, and which provider will resolve each capability."
argument-hint: "[optional suite: qa | dev | devsecops]"
---

# adeva-tools

User input: the text the user typed along with the command

## Language
- Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are.
- Write artifacts in the artifact language and keep canonical tokens verbatim in English (see *Language* and *Canonical tokens* in `.adeva/adeva-tools.md`).

## Rules
- **Read-only.** You do not modify project or configuration files.
- Do not invent states: whatever you cannot check stays `unverified`.
- Do not invoke capabilities that generate artifacts to "test" a suite. If a suite shows up as installed, its real permission is confirmed on the first invocation of a phase.

## Steps
1. Read `.adeva/adeva-tools.json` (configuration: `provider`, enabled `suites`) and `.adeva/adeva-capabilities.json` (catalog: `suites`, `capabilities`). If `adeva-capabilities.json` does not exist, the kit is outdated: say that it should be reinstalled and use the catalog that `adeva-tools.json` carries.
2. Apply the **ADEVA tools verification** of `.adeva/adeva-tools.md` to each suite (or only to the one given in the input):
   - If you are ADEVA CLI, use the *Adeva MCP status* from your system instructions, which includes the account's plan.
   - In any other agent, check your tools: a server with one of the `server_hints` and its `marker_tool`.
3. Show a table per suite: suite, state (`available`, `not-installed`, `no-permission`, `mcp-error`, `disabled`, `unverified`), detected server or prefix and number of Adeva tools found.
4. Show a second table per catalog capability: capability, phases that use it (`used_by`) and how it will be resolved today: `mcp` of which suite, `manual` (if its `manual_mode` is `equivalent`) or `not-in-plan` (if it is `none`: it is not run and does not block). For those going to manual, say what is lost (for example, automatic publication or the server's template).
5. If `provider` is not `auto`, say so: it overrides the verification.
6. If any suite is not available, show for those suites the *What each suite adds* table of `.adeva/adeva-tools.md` (without the MCP vs. with the MCP), say that the Adeva MCPs come with the paid plans and how to get them, and make clear that ADEVA SDD works fully without them: nothing is blocked.
7. Suggest the next step: `adeva-constitution` if the project has no constitution yet, or the current phase according to `specs/README.md`.
