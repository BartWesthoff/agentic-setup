# mardehaym vibe-coded-app checklist (Oct 15, 2026)

Source: https://x.com/mardehaym/status/2110705357492203564

"Every week someone tells me they vibe-coded their app over the weekend and
don't need developers anymore. Before it touches a paying customer, make sure
it includes: ..." — a ~120-item checklist of what a vibe-coded app needs
before a paying customer. Joke framing ("wishing them the best 🫡"), but the
checklist is real and comprehensive.

## Verdict

Mostly a joke post, but the checklist is a **real production-readiness
rubric**. High value as input for test/design/ui/monitoring skills and for the
factory's reviewer role.

## The checklist, grouped (the useful input)

### Auth & identity
schema designed (not AI-improvised table-by-table); login that survives a
`+` in email; password reset links that expire + work once; MFA + recovery path
for lost phone; sessions time out + kill-all-sessions; SSO; SAML; SCIM (fired
employee loses access on offboard); roles/permissions deeper than admin/everyone;
checks that stop user A reading user B's data by changing a URL number; tenant
isolation; admin "log in as this user" with audit trail; rate limits on login;
lockouts that don't lock out the CFO.

### Data & migrations
migrations that run forward + roll back; migrations that don't lock the main
table at 2pm Tuesday; indexes (instant on 50 rows times out on 5M); connection
pooling; backups every night + **tested restore** ("a backup you've never
restored is a hope"); point-in-time recovery; soft deletes; server-side
validation; timezones stored right; apostrophes/emoji/accents/RTL in every
field; money as integers (0.1+0.2≠0.3); currency/rounding/tax per country; data
model that survives the second customer's "one small change"; idempotency keys;
dedup for quadruple-submit; pagination on page 400; exports; imports that
survive a 2009 CSV; retention rules + code that deletes what the contract says.

### Security
secrets out of code/repo/AI-chat-history; rotate every key the AI pasted;
confirm every package the AI installed exists and is the one you meant;
dependency scanning; input sanitization everywhere; OWASP (SQLi, XSS, CSRF...);
file uploads scanned + size-limited + stored where they can't execute; CORS not
"allow everything"; security headers on every response; encryption at rest +
in transit; least-privilege for everyone **including the AI agent holding
production credentials**; logs that record who did what without passwords/tokens/
card numbers; pen test before the enterprise customer's own; security
questionnaire with evidence; vulnerability disclosure process; stolen-laptop plan;
SOC 2 (policies + evidence + auditor, not a checkbox); HIPAA (BAA with every
vendor incl. AI model provider); audit trails showing who VIEWED a record;
PCI scope (card numbers out of DB); GDPR deletion reaching every table/backup/log;
data residency (EU only); quarterly access reviews signed off.

### Infra & ops
dev/staging/prod that match; infra as code (setup not in one person's memory);
deploy pipeline runs tests before customers; one-click rollbacks (Friday deploys
happen); zero-downtime deploys; feature flags; autoscaling for Monday spike; CDN
(Singapore fast); DNS/SSL/renewals that don't expire on a Sunday; background job
queues; retries with backoff; dead-letter queue; cron that doesn't run twice on a
second server; caching + clearing on data change; SPF/DKIM/DMARC (password
resets not in spam); bounce/complaint handling; storage rules (stop paying for
2021 temp files); **cost alerts so a runaway agent loop shows up same day, not
on the invoice (they learned this for $1,382.59)**; disaster recovery plan written
+ tested yearly; second region if contract promises uptime one region can't.

### Observability & on-call
structured logs searchable at 3am; error tracking that groups the same bug
(not 4,000 emails); uptime checks from outside your network; alerts that page a
human, tuned to stop paging for nothing; dashboards for latency/error/throughput;
tracing for one slow request across services; on-call rotation + a person who
picks up; runbooks ("queue depth critical" meaning); postmortems that change
something; status page customers check before emailing you.

### Testing
unit tests written by someone who knows what the logic should do; integration
tests for every third-party API; E2E for signup/checkout/money flows; load
testing before the launch email; test data that looks like production without
being it; regression tests (fixing bug 41 doesn't bring back bug 12); testing on
the five-year-old laptop your biggest customer's ops team uses; accessibility
compliance (enterprise contract requires it).

### Billing & API
subscriptions/upgrades/downgrades/proration; failed-payment retries + dunning;
invoices with PO number (procurement won't pay without it); sales tax/VAT;
refunds/credits/partial refunds; usage metering matching billing to the cent;
annual contracts with custom terms; revenue reports finance can reconcile;
webhooks that verify signatures + retry with delivery log; versioned API; API
keys customers create/revoke; API rate limits; plan for a third-party API
changing format unannounced; OAuth token refresh.

### AI-specific
protection against prompt injection in every field that reaches the model;
customer/patient data kept out of prompts that leave your network; model spend
cap per customer (one heavy user can't run up your bill); **evals, so you find
out when a model update makes your answers worse**; fallback for the afternoon
your model provider goes down; migration plan for the day your model gets
deprecated; prompt/output logs for debugging minus what you're not allowed to
keep; **a human approval step for anything the AI does that can't be undone**.

### UX & frontend
pages that load on hotel wifi; empty/loading/error states on every screen;
error messages a customer can act on (not "something went wrong"); forms keep
what people typed when a field fails; emails render in every mail client;
notifications people can turn off; undo; keyboard nav + screen reader support;
translations with dates/numbers per locale; back button that does what people
expect.

### Code & process
code a human can read; code review on every change; branching strategy (two
people without overwriting); monthly dependency upgrades; framework upgrades
before the old version stops getting patches; **deleting the dead code the AI
left behind from its first three attempts**; splitting the 2,000-line file the
AI kept appending to; architecture decisions written down with reasons; README
that gets a new engineer running locally in under an hour; docs for whoever
inherits this; admin panel for ops; support tooling; changelog customers can
read; terms/privacy policy matching what the code does; every account/domain/repo
in the company's name (not the prototype builder's); **bus factor higher than one**.

### The people it still needs (the punchline)
reading every line the AI wrote before it ships (senior engineer); designing
the data model before the second customer breaks it (backend); explaining why
the AI's fix for one bug created two new ones (senior, again); deploys/rollbacks/
servers/cloud bill (DevOps); answering the page at 3am when payments stop (on
call); patching the framework the week a vulnerability goes public (security);
walking an auditor through patient data (security/compliance); testing what the
AI says it tested (QA); running a migration on a live database without losing a
row (backend); saying no to the feature that breaks three others (tech lead);
turning "works on my laptop" into "works for every customer at once" (architect);
debugging the code when the AI that wrote it can't (senior); remembering why it's
built this way a year from now (someone who was there).

## What we can use

1. **Production-readiness rubric** → the factory's reviewer role can use this
   checklist as the rubric for "is this app ready for a paying customer."
2. **AI-specific section** → the strongest input: prompt injection protection,
   model spend cap, evals (model update makes answers worse), fallback for
   provider down, model deprecation plan, human approval for irreversible AI
   actions. These feed the factory's reviewer + the monitoring persona.
3. **Testing section** → confirms our policy: unit tests by someone who knows
   the logic (human), integration for third-party APIs, E2E for money flows,
   regression tests. Pairs with docs/testing.md.
4. **Cost alerts** → "a runaway agent loop shows up same day, not on the invoice
   ($1,382.59)" — a monitoring skill should watch agent-loop cost. Pairs with
   kunchenguid's self-improve loop and the factory.
5. **Dead code / 2,000-line file / bus factor** → code-hygiene checklist for the
   factory's reviewer (delete AI dead code, split append-only files, bus factor).
6. **The people punchline** → the factory can't replace the senior engineer who
   reads every line, designs the data model, says no to breaking features. Our
   oversight posture (AGENTS.md) matches this.

## Status

Reference only. Not implemented. The checklist is recorded as a
production-readiness rubric for the factory reviewer, the AI-specific section
for the monitoring persona, and the testing/cost/code-hygiene sections for our
existing policies.
