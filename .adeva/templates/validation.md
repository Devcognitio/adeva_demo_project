# [Compliance validation — in the artifact language] — [SPEC-NNN] <title>

**[Evaluated against — in the artifact language]:** [spec.md](spec.md) · [tasks.md](tasks.md)
**[Date — in the artifact language]:** <YYYY-MM-DD>
**[Code evaluated — in the artifact language]:** commit `<hash>`
**[Round — in the artifact language]:** <N>

## 1. [RF-by-RF verification — in the artifact language]
| RF | [Evidence (test / ADEVA case / report) — in the artifact language] | [Result — in the artifact language] | [State — in the artifact language] |
| :--- | :--- | :--- | :---: |
| **RF-01** (<summary>) | <...> | <...> | ⬜ |

## 2. [Success and completion criteria — in the artifact language]
| ID | [Result — in the artifact language] | [State — in the artifact language] |
| :--- | :--- | :---: |
| **SC-01** | <...> | ⬜ |
| **CF-01** | <...> | ⬜ |

## 3. [ADEVA evidence — in the artifact language]
| [Capability — in the artifact language] | [Provider — in the artifact language] | [Report — in the artifact language] | [Result — in the artifact language] |
| :--- | :--- | :--- | :--- |
| [Test cases — in the artifact language] (`qa.test-case`) | <...> | `.adeva/approved/test-cases/...` | <...> |
| Code review (`qa.code-review` / `dev.pr-review`) | <...> | `.adeva/approved/code-review/<work-item>-review.md` | <score>/100 · <verdict> |
| [API tests — in the artifact language] (`qa.api-testing`) | <...> | <path> | <passed / failed> |
| [Web / mobile E2E tests — in the artifact language] | <... or not-run: not-in-plan> | <path or —> | <passed / failed / —> |
| [Non-functional — in the artifact language] (`qa.non-functional`) | <...> | <path or N/A> | <...> |
| [Secrets — in the artifact language] (`devsecops.secret-scanning`) | <...> | `.adeva/reports/secret-scanning/secret-scanning-...` | <findings or none> |
| [LLM SAST — in the artifact language] (`devsecops.sast-llm`) | <...> | <path or N/A: no LLM integration> | <...> |
| Security gate (`devsecops.security-gate`) | <... or not-run: not-in-plan> | `.adeva/reports/security-gate/security-gate-...` | <APPROVE · WARN · BLOCK · —> |

## 4. [Code review — in the artifact language]
| [Field — in the artifact language] | [Value — in the artifact language] |
| :--- | :--- |
| [Reviewer — in the artifact language] | <subagent without history · another session · another model · person> (<other than the author>) |
| [Score / minimum — in the artifact language] | <X>/100 · <minimum M/100> |
| [Open findings — in the artifact language] | Critical <n> · High <n> · Medium <n> · Low <n> |
| [Findings not reproduced (discarded) — in the artifact language] | <IDs and reason, or none> |
| [Round / maximum — in the artifact language] | <N> / <MAX> |

## 5. [Quality gates and exit criterion — in the artifact language]
- [ ] [Every task in `tasks.md` is marked `[x]` — in the artifact language]
- [ ] [Test suite green — in the artifact language]
- [ ] [Build with no errors — in the artifact language]
- [ ] [Independent code review with a score ≥ the constitution's minimum — in the artifact language]
- [ ] [Security gate without `BLOCK`, or `not-run: not-in-plan` (without DevSecOps it does not apply: it is checked and stays visible in section 3) — in the artifact language]
- [ ] [Zero open Critical or High findings — in the artifact language]
- [ ] [Each Medium finding with a documented decision (fixed or accepted limitation) — in the artifact language]

## 6. [Accepted limitations — in the artifact language]
| ID | [Severity — in the artifact language] | [Condition in which it occurs — in the artifact language] | [Affected RF / SC — in the artifact language] | [Decision — in the artifact language] | [Owner — in the artifact language] | [Date — in the artifact language] |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| <N-01> | <Medium · Low> | <...> | <...> | <accepted; suggested fix or change> | <name> | <YYYY-MM-DD> |

## 7. [Coverage with the Adeva MCPs — in the artifact language]
| [Left out or in manual mode — in the artifact language] | [What the MCP would have added — in the artifact language] | Suite |
| :--- | :--- | :--- |
| <security gate: not-run> | <secret detection, LLM SAST and security gate> | DevSecOps |
| <E2E / mobile tests: not-run> | <execution with Playwright / Maestro and report> | QA |
| <code review in manual mode> | <the server's X/100 rubric and validation of the report> | QA |

[The Adeva MCPs come with the paid plans; ask Devco to activate them. — in the artifact language]

## 8. [Verdict — in the artifact language]
**VERDICT:** <SPEC MET · SPEC MET WITH ACCEPTED LIMITATIONS · PARTIAL COMPLIANCE · SPEC NOT MET>

<Justification, pending items or blockers.>
