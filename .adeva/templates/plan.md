# [Implementation plan — in the artifact language] — [SPEC-NNN] <title>

**[Based on — in the artifact language]:** [spec.md](spec.md) · [qa-review.md](qa-review.md) · [[constitution — in the artifact language]](../../.adeva/memory/constitution.md)
**[Date — in the artifact language]:** <YYYY-MM-DD>

## 1. [Technical context — in the artifact language]
| [Aspect — in the artifact language] | [Value — in the artifact language] |
| :--- | :--- |
| **[Language / version — in the artifact language]** | <...> |
| **[Main dependencies — in the artifact language]** | <...> |
| **[Storage — in the artifact language]** | <...> |
| **[Testing — in the artifact language]** | <...> |
| **[Target platform — in the artifact language]** | <...> |
| **[Constraints — in the artifact language]** | <performance, security, regulations> |
| **[System context — in the artifact language]** | [contexts/SYSTEM_CONTEXT.md](../../contexts/SYSTEM_CONTEXT.md) |

## 2. Constitution Check (GATE)

| [Principle — in the artifact language] | [Complies — in the artifact language] | [Note — in the artifact language] |
| :--- | :---: | :--- |
| I. [The spec rules — in the artifact language] | ☐ | |
| II. [WHAT / HOW separation — in the artifact language] | ☐ | |
| III. Test-First | ☐ | |
| IV. [One task at a time — in the artifact language] | ☐ | |
| V. [Full traceability — in the artifact language] | ☐ | |
| VI. [Controlled change — in the artifact language] | ☐ | |
| VII–IX. [Project principles — in the artifact language] | ☐ | |
| X. [Simplicity — in the artifact language] | ☐ | |

**[Result — in the artifact language]:** <PASS · FAIL (see Complexity Tracking)>

## 3. [Research — in the artifact language]
- **[Unknown — in the artifact language]:** <...> · **[Decision — in the artifact language]:** <...> · **[Rationale — in the artifact language]:** <...> · **[Alternatives evaluated — in the artifact language]:** <...>

## 4. [Affected components — in the artifact language]
| [Repository / module — in the artifact language] | [Type of change — in the artifact language] |
| :--- | :--- |
| <...> | <new / modified> |

## 5. [Design — in the artifact language]
### 5.1. [Data model — in the artifact language]
<Entities, fields, relationships, validation rules, state transitions.>

### 5.2. [Contracts / interfaces — in the artifact language]
<Exposed operations, inputs, outputs, errors. No code.>

### 5.3. [Main flow — in the artifact language]
<Sequence of interaction between components.>

## 6. [Technical decisions — in the artifact language]
### [Decision — in the artifact language] 1: <title>
- **[Justification — in the artifact language]:** <...>
- **[Rejected alternative — in the artifact language]:** <...> — <why>

## 7. [Test strategy — in the artifact language]
- **[Unit — in the artifact language]:** <...>
- **[Boundary values — in the artifact language]:** <extremes of the spec's domain and of the data type>
- **[Differential / property-based — in the artifact language]:** <oracle or property, input generator and volume; or N/A with a reason (the spec promises neither exactness nor open-ended ranges)>
- **[Integration / contract — in the artifact language]:** <...>
- **[ADEVA functional — in the artifact language]:** <API (curl) · web E2E (Playwright MCP) · mobile (Maestro)>
- **[ADEVA non-functional — in the artifact language]:** <performance / load, if applicable>
- **[ADEVA test data — in the artifact language]:** <tables and volumes>
- **[Additional coverage (`dev.test-generator`) — in the artifact language]:** <existing code to cover, or N/A>
- **[Security gate — in the artifact language]:** <secret-scanning + security-gate; sast-llm if the code uses an LLM, or N/A with a reason>

**[ADEVA tools — in the artifact language]** ([according to the verification in `.adeva/adeva-tools.md` — in the artifact language]):

| [Capability — in the artifact language] | [Suite — in the artifact language] | [Planned provider — in the artifact language] |
| :--- | :--- | :--- |
| <`qa.api-testing`…> | <QA · DEV · DevSecOps> | <mcp · manual · not-in-plan (security, E2E, mobile)> |

## 8. [Risks and deployment — in the artifact language]
- **[Deployment order — in the artifact language]:** <...>
- **[Risks — in the artifact language]:** <...>

## 9. Complexity Tracking
| [Violation — in the artifact language] | [Why it is needed — in the artifact language] | [Simpler alternative rejected because — in the artifact language] |
| :--- | :--- | :--- |

## 10. [Traceability matrix — in the artifact language]
| RF | [Component — in the artifact language] | [Planned test — in the artifact language] |
| :--- | :--- | :--- |
| **RF-01** | <...> | <...> |
