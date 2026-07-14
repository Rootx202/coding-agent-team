# Workflow Detail

## Phase 1 — Plan

Write `PLAN.md` in the project root before touching code:

```markdown
# PLAN: <feature/task name>

## Scope
What this task does and, explicitly, what it does not do.

## Architecture decisions
Key choices and why (e.g. "using Redis for session cache because X").

## Task breakdown
1. ...
2. ...

## Non-goals
Things intentionally out of scope, so a reviewer doesn't flag them as gaps.
```

This file is the only durable "memory" any subagent will have about this
task beyond its own prompt. Keep it current as decisions change.

## Phase 2 — Implement (sequential, main agent)

Do the actual coding yourself, in the main conversation. If you need to
understand a large or unfamiliar part of the codebase first, delegate that
*exploration* — not the writing — to `agents/research-scout.md`:

> Example prompt to research-scout: "Investigate how authentication
> currently works in this repo: which files define the session model, how
> tokens are issued and validated, and where rate limiting hooks in. Return
> a short summary with file:line references. Do not modify anything."

Bring only the scout's summary back into your context, not its raw
exploration trail.

## Phase 3 — Parallel review (once there's a real diff)

Invoke the review subagents together via the Agent tool, each with a
narrow, distinct mandate so they don't duplicate each other's work:

- `security-reviewer` — vulnerability classes only (see its file for scope)
- `test-coverage` — gaps, missing edge cases, whether tests actually assert
  behavior rather than just running the code
- `code-reviewer` — architecture, duplication, naming, maintainability
- `performance-reviewer` — only if the task has a performance dimension
  (hot paths, N+1 queries, large payloads); skip it otherwise

Each should return a short structured list, not an essay — see
`verification.md` for the expected format.

## Phase 4 — Fix

You triage the combined findings yourself. Don't let review subagents edit
code directly — separating "find" from "decide/fix" avoids one subagent's
fix silently invalidating another's finding, and keeps you as the single
source of truth on what changed and why (update `PLAN.md`'s decisions
section if a finding changes an architecture choice).

## Phase 5 — Verification gate

See `verification.md`. Don't mark a task complete until the concrete gate
passes — not because a subagent said "looks good."

## When the task is genuinely parallel-implementation-shaped

If (and only if) the user's task is two or more modules with a **frozen,
already-agreed interface** between them (e.g., a REST contract both sides
already signed off on, or a shared types file that won't change), it's
legitimate to hand each module to a separate implementation subagent in
parallel. Give each one:
- the frozen interface/contract, verbatim, in its prompt
- an explicit instruction not to change the shared contract
- its own narrow slice of the codebase to touch

Then run the same Phase 3 review across the combined result before calling
it done — parallel implementation doesn't skip the review gate, it just
adds an integration-check item to it (do the pieces actually fit together
at the frozen interface).
