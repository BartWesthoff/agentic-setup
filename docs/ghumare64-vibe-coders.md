# ghumare64 vibe-coder thread — lessons (Oct 17, 2026)

Source tweets:
- https://x.com/ghumare64/status/2111332908657148356 ("Who's gonna tell vibe
  coders about..." — security checklist: SQL Injection, XSS, CSRF, CORS, SSRF,
  IDOR, Path Traversal, Mass Assignment, Clickjacking, CSP, Security Headers,
  Input Validation, Server-Side Authorization, Row-Level Security, Least
  Privilege...)
- https://x.com/ghumare64/status/2111333137792004182 (continuation: Public S3
  Buckets, Presigned URLs, Cloud Billing Alerts, Unit Tests, Integration Tests,
  E2E Tests, Contract Testing, Flaky Tests, Mocking, Regression Tests, Smoke
  Tests, Property-Based Testing, Fuzzing, Error...)

## Verdict

Mostly a joke/meme post (a long list of things "vibe coders" don't know), but
the lists are real checklists. High engagement (6.6k likes on the first). The
value is the CHECKLIST itself, not the joke.

## What we can learn (for test/design/UI/monitoring skills)

### Security checklist (tweet 1)
The list is a real security-audit checklist for agent-built apps:
SQL Injection, XSS, CSRF, CORS, SSRF, IDOR, Path Traversal, Mass Assignment,
Clickjacking, CSP, Security Headers, Input Validation, Server-Side
Authorization, Row-Level Security, Least Privilege.

Lesson: a **security-review skill** (or persona) should run this checklist
against any agent-built app. This pairs with mantis (security-audit factory,
19 skills) and the factory's reviewer role. The checklist becomes the skill's
rubric.

### Testing/ops checklist (tweet 2)
The continuation lists testing + ops concerns: Public S3 Buckets, Presigned
URLs, Cloud Billing Alerts, Unit Tests, Integration Tests, E2E Tests, Contract
Testing, Flaky Tests, Mocking, Regression Tests, Smoke Tests,
Property-Based Testing, Fuzzing, Error handling.

Lesson: this is a **testing/ops checklist** that overlaps our testing policy
(docs/testing.md). Note it lists "Unit Tests" as a concern — but our policy
bans agent-written unit tests. The reconciliation: the checklist is about
WHAT to test (intent, contract, E2E, fuzzing), not about writing unit tests.
Contract testing, fuzzing, property-based testing, smoke tests are the
intent-level tests we keep.

### Monitoring checklist (implied)
Public S3 Buckets, Presigned URLs, Cloud Billing Alerts → these are
**monitoring/ops** concerns. Lesson: a monitoring skill should watch for
leaked buckets, presigned-URL abuse, and billing alerts. This is the
"monitoring" input the user mentioned.

## How it fits our stack

- **Factory security reviewer**: use the tweet-1 checklist as the rubric for
  the `reviewer` role skill (security audit of agent-built apps).
- **Testing policy**: the tweet-2 checklist confirms the intent-level testing
  focus (contract, fuzzing, property-based, smoke) and the E2E emphasis; it
  does not override the unit-test ban.
- **UI/testing skills**: break-ui (emil) covers the UI worst-case angle; the
  security checklist covers the backend angle. Both feed the persona/skill set.
- **Monitoring**: a future monitoring skill/persona watching S3/presigned/billing.

## Status

Reference only. Not implemented. The checklists are recorded so the factory's
reviewer skill and the testing/monitoring skills can use them later.
