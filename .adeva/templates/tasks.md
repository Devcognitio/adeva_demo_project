# [Tasks — in the artifact language] — [SPEC-NNN] <title>

**[Based on — in the artifact language]:** [spec.md](spec.md) · [plan.md](plan.md)
**[Estimate per task — in the artifact language]:** <20 to 30 minutes>
**[Suggested MVP — in the artifact language]:** US1

## [Phase 1: Setup — in the artifact language]
- [ ] T001 <prepare structure / dependencies>
  - **RF:** N/A · **Done when:** <binary condition>

## [Phase 2: Foundational — in the artifact language]
- [ ] T002 <data model / migration / base types>
  - **RF:** RF-01 · **Done when:** <...>
- [ ] T003 [P] <test data with ADEVA test-data>
  - **RF:** RF-01 · **Done when:** <dataset approved in `.adeva/approved/test-data/`>

## [Phase 3 — in the artifact language]: US1 — <title> (P1) 🎯 MVP
- [ ] T004 [P] [US1] <test of ... in `<path>`>
  - **RF:** RF-01 · **Done when:** <`<test_a>` and `<test_b>` fail; `<test_c>` already passes because of <T00N> (or "all fail")>
- [ ] T005 [US1] <implement ... in `<path>`>
  - **RF:** RF-01, RF-02 · **Done when:** <tests of T004 green>

## [Phase 4 — in the artifact language]: US2 — <title> (P2)
- [ ] T006 [US2] <...>
  - **RF:** RF-03 · **Done when:** <...>

## [Phase N: Polish and closing — in the artifact language]
- [ ] T0NN <differential / property-based tests in `<path>` (if the plan foresees them)>
  - **RF:** <RF with exactness or ranges> · **Done when:** <<N> generated cases against <oracle> with no differences>
- [ ] T0NN <run the API functional tests with `curl` (any plan)>
  - **RF:** <RF with an API> · **Done when:** <report with no failures>
- [ ] T0NN <run the ADEVA web / mobile E2E tests (requires the ADEVA QA MCP)>
  - **RF:** <RF with a UI> · **Done when:** <ADEVA report with no failures, or recorded as `not-run: not-in-plan` if the MCP is not available>
- [ ] T0NN <documentation>
  - **RF:** N/A · **Done when:** <...>

## [Dependencies — in the artifact language]
- [Setup → Foundational → stories in priority order → Polish — in the artifact language].
- [Within each story: tests → models → services → interface — in the artifact language].

## [Value coverage cross-check — in the artifact language]
| [Value (SC / edge case / TC) — in the artifact language] | [Task — in the artifact language] |
| :--- | :--- |
| <SC-01: 0.01> | <T00N> |