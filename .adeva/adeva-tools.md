# ADEVA tools contract

Always reply in the language of the user's latest message, even though these instructions are in English. Keep code, identifiers and proper nouns as they are.

ADEVA SDD commands never call a specific tool: they ask for a **capability** (`qa.user-story`, `dev.impact-analysis`, `devsecops.security-gate`…). Two files resolve it:

- [`adeva-capabilities.json`](adeva-capabilities.json): **catalog** of capabilities, suites and providers. The kit maintains it and replaces it on every update; do not edit it in the project.
- [`adeva-tools.json`](adeva-tools.json): the project's **configuration** (`provider`, `resolution_order`, `language` and which `suites` to use). It is kept on reinstall. If it is from version 1.x and carries its own catalog (`capabilities`, `providers`), ignore that catalog: the current one is `adeva-capabilities.json`.

There are three suites, each with its own MCP server: **ADEVA QA** (`qa.*`), **ADEVA DEV** (`dev.*`) and **ADEVA DevSecOps** (`devsecops.*`). ADEVA SDD is free and works fully without them; the Adeva MCPs come with the paid plans. Without the suite, each capability follows its `manual_mode` in the catalog:

- **`equivalent`:** the agent produces the equivalent artifact (manual mode), with the same rules and paths.
- **`none`** (DevSecOps security, web E2E and mobile): it is not simulated. It is recorded as **`not-run: <reason>`** wherever the phase asks for it (task, plan or `validation.md`) and it **never blocks** a phase or the verdict. The reason is the real state of the suite: `not-in-plan` if it is not installed or the plan does not include it; `mcp-error` or `no-permission` if it should be there and failed (say so, so that the user can retry later).

## Language

- **Chat:** always reply in the language of the user's latest message.
- **Artifact language:** artifacts (constitution, `SYSTEM_CONTEXT.md`, specs, reviews, plans, tasks, change logs, validations, stories, test cases and reports) are written in the `language` of `adeva-tools.json` when the project sets one (for example `"es"`: the project's convention). With `"auto"` (the default) or without the field, the artifact language is the language of the user's latest message. When you edit an existing artifact, keep its language: never mix languages within one artifact. `language` in `adeva-tools.json` is the single source of the artifact language: the constitution's *Language* section records the same value; if they differ, follow `adeva-tools.json` and tell the user so they can align the constitution.
- **MCP calls:** pass the artifact language as `preferred_language` (an ISO code such as `es`, `en` or `pt`; with `"auto"`, the code of the user's language).
- **Canonical tokens** (statuses, verdicts, markers) are written and read verbatim in English in every language; there are no translated or legacy forms. Projects installed with a kit older than 0.6.0 must be reinstalled before use (see the README).

### Templates

The templates in `.adeva/templates/` separate canonical markers from display text:

- **Canonical markers** are read by scripts, commands or servers: they stay verbatim, in English. Each command lists the markers of the template it uses.
- **Display text** is every placeholder of the form `[… — in the artifact language]`: replace the whole placeholder with that text written in the artifact language (for example, `## 1. [Business context and problem — in the artifact language]` becomes `## 1. Contexto y problema de negocio` in a Spanish project).
- **Content placeholders** `<…>` describe what to write: replace them with real content in the artifact language.
- The `[SPEC-NNN] <title>` heading is filled in by the scripts with the spec's ID and title; keep it.

### Canonical tokens

| Group | Canonical token |
| :--- | :--- |
| Not executed | `not-run: <reason>` |
| Reason | `not-in-plan` |
| Reason | `mcp-error` |
| Reason | `no-permission` |
| Provider | `manual` |
| Suite state | `available` · `not-installed` · `no-permission` · `mcp-error` · `disabled` · `unverified` |
| Provider status (catalog) | `available` · `pending` |
| Spec status | `draft` · `in-qa` · `approved` · `in-implementation` · `met` · `met-with-limitations` · `partial` · `not-met` · `suspended` |
| Spec phase | `1. Constitution` · `2. Spec` · `2b. Clarify` · `3. QA` · `4. Plan` · `5. Tasks` · `5b. Analyze` · `6. Implementation` · `7. Validation` · `8. Change` |
| Spec fields | `Work item` · `Status` · `Author` · `Created` · `Approved` · `ADEVA story` |
| Pending field value | `pending` |
| Clarifications | `### Session YYYY-MM-DD` · `- Q: … → A: …` |
| Task field | `Done when` |
| Change status | `proposed` · `approved` · `rejected` |
| Constitution Check | `PASS` · `FAIL` |
| Adeva QA result (test case) | `PASS` · `HEALED` · `FAIL` · `BLOCKED` · `NOT EXECUTED` |
| Adeva QA credential reference | `secret:NAME` (an environment variable name; never the value) |
| Severity (review) | `Critical` · `High` · `Medium` · `Low` |
| Verdict | `SPEC MET` · `SPEC MET WITH ACCEPTED LIMITATIONS` · `PARTIAL COMPLIANCE` · `SPEC NOT MET` |
| Verdict label | `VERDICT` |
| Constitution footer | `Version` · `Ratified` · `Last amended` |

## Adeva MCP servers

They are remote servers (HTTPS) with OAuth 2.0 + PKCE sign-in and the Devco account.

| Suite | Server | claude.ai connector | Suggested name (`claude mcp add`) | Tools that ADEVA SDD uses |
| :--- | :--- | :--- | :--- | :--- |
| QA | `adeva-mcp-qa` | Adeva QA | `adeva-qa` | `adeva-qa-system-context`, `adeva-user-story`, `adeva-test-case`, `adeva-test-data`, `adeva-code-review`, `adeva-non-functional`, `adeva-api-testing`, `adeva-functional-automation`, `adeva-mobile-functional` |
| DEV | `adeva-mcp-dev` | Adeva Dev | `adeva-dev` | `adeva-impact-analysis`, `adeva-test-generator`, `adeva-pr-review` |
| DevSecOps | `adeva-mcp-devsecops` | Adeva DevSecOps | `adeva-devsecops` | `secret_scanning`, `sast_llm`, `security_gate` |

How to connect them (Devco provides the endpoint):
- **ADEVA CLI:** they connect on their own according to the account's plan (`free` none; `basic`, `pro` and `enterprise` one, two or three). `/whoami` shows the plan and `/sdd status` the state of each MCP.
- **Claude Code:** `claude mcp add --transport http <suggested name> <endpoint>`; the first use opens the sign-in.
- **claude.ai and Cowork:** add the connector from the connectors settings.
- **Other agents:** add a remote HTTP MCP server with the endpoint in the agent's MCP configuration.

Afterwards, `adeva-tools` confirms which suites became available.

### What each suite adds

| Suite | Without the MCP (free) | With the MCP (paid plans) |
| :--- | :--- | :--- |
| **QA** | The agent writes the story, cases, context, test data and code review with the kit's rules; the artifacts stay local. Web and mobile E2E tests are not run. | Devco's templates and QA Framework; every artifact validated by the server (markers, human approval); publication flow to Jira, Confluence, Azure DevOps, GitHub, GitLab or Slack; code review with the server's X/100 rubric; web (Playwright) and mobile (Maestro) E2E tests; test data with controlled database access; performance and load test proposal (K6). |
| **DEV** | The agent analyzes the impact of a change and proposes tests on its own. | Devco methodologies for impact analysis, test generation (normal, boundary and error) and PR review, with traceable reports in `.adeva/reports/`. |
| **DevSecOps** | The security gate is not run: it stays visible as `not-in-plan`. | Secret detection, SAST of LLM integrations (OWASP LLM Top 10) and an APPROVE / WARN / BLOCK security gate before closing each spec. |

### How to tell the user

The goal is for the user to know what they are missing, without interrupting their work:

- **In `adeva-tools`:** show the table above for the suites that are not available.
- **The first time in the session** that a capability goes to manual mode or is `not-run`, say in one line what the MCP would have done and that it comes with the paid plans. Do not repeat it in the same session.
- **When closing a validation** with something `not-run` or in manual mode, fill in section 7 (coverage with the Adeva MCPs) of `validation.md` with what was left out.
- Be factual: do not exaggerate, do not insist, and never condition or block the work for not having a plan.

## ADEVA tools verification

Before the first capability of a session (and always in `adeva-tools`), determine the state of each suite enabled in `adeva-tools.json`. Do not invent states.

1. **If you are ADEVA CLI**, the state already comes in your system instructions (*Adeva MCP status*): use it as is, do not deduce it. It depends on the account's plan; on the `free` plan there is no Adeva MCP and every capability goes to manual.
2. **In any other agent**, check your available tools:
   - **Installed:** you have tools from a server whose name contains one of the suite's `server_hints` (for example `mcp__claude_ai_Adeva_QA__adeva-user-story`), and its `marker_tool` is among them.
   - **Available:** it is installed and its connection shows no error. A listed tool means that the agent already connected and authenticated with that server.
   - **No permission:** the first invocation answers 401, 403 or that the plan does not include that MCP. It is only known when invoking.
   - If you cannot list your tools, say so and mark the suite as `unverified`: it is confirmed on the first invocation.
3. Possible states: `available`, `not-installed`, `no-permission`, `mcp-error`, `disabled` (in `adeva-tools.json`) and `unverified`. With any state other than `available`, its capabilities follow their `manual_mode`; the state is the reason that is recorded.
4. With a suite that is not available, its capabilities follow their `manual_mode` (manual mode or `not-in-plan`). Say so once per session, without insisting (see *How to tell the user*), together with what it adds and how to get it: the Adeva MCPs come with the paid plans; in ADEVA CLI, with a plan that includes that MCP (`/whoami` shows the plan); in other agents, by adding the MCP server to their configuration (in Claude, the claude.ai connector or `claude mcp add`) with the URL that Devco provides.

## How to resolve a capability (instructions for the agent)

1. Read `adeva-tools.json`. If `provider` is not `auto`, use that provider and do not try others. If the capability's suite is `false`, use manual.
2. With `provider: auto`, try in the order of `resolution_order` **only the providers with `status: "available"`** in `adeva-capabilities.json`; the others (for example `pending`) are skipped without trying them:
   1. **adeva-cli:** run the `detect` command. If it answers, invoke the capability with its `cli` field (or with `providers.adeva-cli.invoke`), passing the inputs in a temporary JSON file (`--input`) and reading the `--json` output. If **you are ADEVA CLI**, do not invoke yourself as a process: use the **mcp** step with your tools.
   2. **mcp:** if the suite is **available** (see the verification), use the tool of **that server** whose name is or ends with the capability's `mcp` field. Each agent adds its own prefix (`adeva-qa__adeva-user-story` in ADEVA CLI, `mcp__<server>__adeva-user-story` in Claude Code). Never use a tool from another suite: `qa.system-context` is `adeva-qa-system-context` (QA), not `adeva-dev-system-context` (DEV). Call it with the capability's inputs (`inputs`) plus `project_root` (project root) and `preferred_language` (the artifact language, see *Language*).
      - **Signed approvals (Adeva QA):** every approved file starts with an `adeva_approval` front matter signed by the server. Write it as is and do not edit it afterwards. When a capability asks for an `approved_*_markdown` (story, cases, code review, test data), send the full file read from disk. If the server answers `blocked_invalid_approval`, ask the user to approve it again; never rebuild it.
   3. **manual:** if the capability has `manual_mode: "equivalent"`, produce the equivalent artifact yourself, at the `produces` path, following the same draft and approval rules. If it has `manual_mode: "none"`, do not simulate it or invent its result: record it as `not-run: <reason>` (see above) and continue.
3. **When to move to the next provider and when to stop:**
   - Move to the next one (and say so) if the provider **does not offer the capability**: the suite is not installed, the tool does not exist, or it rejects the call because of permissions or the plan (401, 403, "the plan does not include this MCP").
   - If the tool answers that **one of its own requirements is missing** (for example `blocked_missing_code_review_approval`), fix the input according to its message and call it again; do not change provider.
   - Stop and report, without changing provider, if the capability exists but **fails while running** (internal error, error in the middle of the flow). Changing provider in the middle of a draft mixes artifacts from two origins.
4. Before invoking, check `requires`: if an approved prior artifact is missing, stop and say which capability or command generates it.
5. Read the capability's `notes`: they say what the server requires.
6. Always tell the user which provider you used (adeva-cli, mcp of which suite, or manual).

## Persistence protocol (who writes the files)

An ADEVA tool does not guarantee that the file ends up on disk. The MCP servers prepare the content and return a *handoff* with fields such as `content_to_persist`, `output_path`, `target_output_path` and `saved_to_disk: false`; **writing it is the agent's job**. With any provider:

1. Read the tool's full response, including the *handoff* instructions (`agent_handoff`, `instruction`).
2. If it carries content to persist (`content_to_persist`, `files` or similar), write it exactly at the given path (`output_path` or `target_output_path`), without summarizing or reformatting. Respect the canonical English markers (`Status: DRAFT`, `[ ] Approved`…).
3. If the response says `saved_to_disk: true`, do not write it again.
4. **Verify by re-reading** the file: it exists, it is not empty and it contains the expected markers. If that fails, report it and do not move to the next phase.
5. If the tool asks the agent to generate the content (for example `mode: delegated_to_user_agent_llm`, or the DEV and DevSecOps tools, which deliver a methodology and a template), generating it is your task: follow its template and return it in the draft or final field it indicates, or write the report at its `target_output_path`. For `qa.code-review`, that generation is done by an independent reviewer (see `adeva-validate`).
6. Some tools ask to inspect the project only by reading files and without a shell; respect that for the duration of the invocation.

## Draft → approval → publication flow

Every capability that produces approvable artifacts (`qa.user-story`, `qa.test-case`, `qa.test-data`…) follows the same cycle. The commands reference it instead of repeating it. DEV and DevSecOps reports are not approved: they are persisted and cited as evidence.

| Step | What the agent does | Typical MCP inputs | Result |
| :--- | :--- | :--- | :--- |
| 1. Draft | Invokes the capability with the business inputs and a **name derived from the spec** (see below). Persists and verifies. | `draft_*_markdown`, `story_name` / `draft_story_name`, `work_item_id` | `.adeva/proposals/<type>/<slug>.md` with `Status: DRAFT` |
| 2. Review | Shows the draft to the user and applies their changes with new draft calls. Never approve on your own. | `draft_*_markdown` | Updated draft |
| 3. Approval | With an explicit "approve", asks for the publication target and the work item, marks `[x] Approved` and sends the **full** content. Writes the approved file, then follows `publish_instructions`. | `approved: true`, `final_*_markdown`, `publish_target`, `publish_reference` | `.adeva/approved/<type>/<ID>-<slug>-<timestamp>.md`; the draft stays in `.adeva/proposals/` as the audit trail |
| 4. Record | Writes the approved path in the spec (for example, the **ADEVA story** field) and the work item id the publication returned. Never deletes or edits the draft. | — | Spec ↔ artifact traceability |

Valid `publish_target` values: `jira`, `confluence`, `azure-devops`, `github`, `gitlab`, `slack`, `solo-local` (server identifiers: send them as they are). With `solo-local` the file ID is `LOCAL`. It is required for `qa.user-story` and `qa.test-case`, and optional for `qa.api-testing` and `qa.test-data` (default `solo-local`).

**Publication is tracker-agnostic.** The approved response carries `publish_instructions`, written by artifact role (the story work item, one child item per test case, a child item "API test plan" with reports as comments, one summary comment for test data) in the target's terms. Publish through the connection to that tracker that the team configured beforehand for the project: its MCP server, REST API or CLI. If there is none in this session, stop and tell the user; never fall back to another target or connection.

### Artifact names
Always pass the spec's short name (`NNN-name`, for example `001-shipping-rate-calculator`) in the capability's `name_input` input: `story_name` / `final_story_name` in `qa.user-story`; `work_item_id` in `qa.test-case`, `qa.code-review`, `qa.non-functional` and the functional tests (or the real Jira or similar ID if there is one); `report_id` in the DEV ones. The QA server names the test cases with `work_item_id`: without it, every draft ends up in `.adeva/proposals/test-cases/test-cases.md`. If the tool still returns a generic path without a name and a draft from another spec already exists at that path, stop and warn before overwriting it.

## Rules common to all providers

- **Adeva MCP paths:** they write their artifacts under `.adeva/` (`proposals/`, `approved/`, `reports/`, `inventory/`); always use the path the tool returns. In older projects those files may be at the root (`approved/`, `proposals/`, `code-reviews/`, `adeva-reports/`): look for them there if they are not under `.adeva/`.
- **Draft first:** every approvable artifact is born in `.adeva/proposals/` and moves to `.adeva/approved/` only with the user's explicit approval (see the flow above).
- **Publication:** when approving, ask for the target and the work item.
- **Data:** no database insert or cleanup without manual approval.
- **Functional tests:** API only with direct `curl` (on any plan, also in manual mode); web and mobile E2E only through the ADEVA QA MCP, without generating local automation scripts. Without that MCP, E2E and mobile tests are recorded as `not-run: <reason>` and do not block.
- **Language:** every artifact in the artifact language (see *Language*).

## Proposed convention for ADEVA CLI

ADEVA CLI already exists as a terminal agent and ships ADEVA SDD built in (`adeva sdd init`, `/adeva-*` commands); there, capabilities are resolved by **mcp** with the tools the CLI connects according to the plan. What is still pending is its **command-line capability mode**, so that *other* agents can use it as a provider. Until it exists, `providers.adeva-cli.status` is `pending` and it is skipped. The kit assumes this interface (to be validated with its team):

```text
adeva <suite> <capability> --project-root <path> --lang <es|en|pt> --input <inputs.json> [--approve] [--publish-target <target>] --json
```

- `<suite>`: `qa`, `dev`, `devsecops` · `<capability>`: the name after the dot (`user-story`, `impact-analysis`…).
- `--input`: the same inputs (`inputs`) that the equivalent MCP tool receives.
- Expected `--json` output: `{ "status": "draft|approved|error", "files": ["<paths>"], "handoff": "<instructions for the agent>", "score": <optional> }`.
- An exit code other than 0 = error; the agent reports it and does not continue.
- Proposal for the ADEVA CLI team: that the CLI writes the files itself and lists them in `files`, or that it returns `content_to_persist` + `output_path` like the MCP. In both cases the agent applies the persistence protocol (in the first one, it only verifies).
- Approval: `--approve` is equivalent to the MCP's `approved: true` and requires `--publish-target`; the artifact's name goes in the inputs under each capability's `name_input` key.
- Detection: `adeva --version` only proves that the binary exists. Proposal: `adeva capabilities --json`, listing the capabilities available for the account and its plan; the agent invokes only the listed ones.

When that mode exists, it is enough to adjust `providers.adeva-cli` (`status: "available"` and `detect`) and the `cli` field of each capability in `adeva-capabilities.json`.
