# Verification Gate

A task built with this skill is done when all of the following are true —
not when it "feels" finished:

## Concrete gate

- [ ] Tests pass (`test-coverage` subagent output confirms, or you ran them
      yourself) — and there is at least one test per non-trivial new
      behavior, not just for the happy path.
- [ ] No unresolved HIGH or CRITICAL findings from `security-reviewer`.
      MEDIUM/LOW findings are triaged (fixed or explicitly deferred with a
      written reason in `PLAN.md`, not silently dropped).
- [ ] `code-reviewer` findings on duplication/architecture are resolved or
      explicitly deferred with a reason.
- [ ] Lint/type-check is clean if the project has one configured.
- [ ] If `performance-reviewer` was invoked, its flagged hot paths have been
      addressed or explicitly accepted as acceptable for this task's scale.
- [ ] `PLAN.md`'s "Non-goals" section still accurately reflects what was
      and wasn't built (update it if scope shifted during implementation).

## Expected subagent return format

Ask each review subagent to return findings in this shape, not prose:

```
## <agent-name> findings

- [SEVERITY] <file>:<line> — <one-line description of the issue>
  <one-line suggested fix, if obvious>
```

Severities: `CRITICAL`, `HIGH`, `MEDIUM`, `LOW`, `INFO`. This keeps the
combined findings scannable and machine-triageable rather than turning
into six paragraphs you have to re-read to extract the actual issues.

## What "done" is not

- Not: all subagents said something positive. Absence of complaint isn't
  the gate; the checklist above is.
- Not: a single subagent's approval standing in for the whole gate (e.g.
  security-reviewer clean but tests were never actually run).
- Not: re-running the same review subagent until it stops finding things —
  if findings are being dismissed rather than fixed, that's the human's
  call to make explicitly, not something to route around by re-prompting.
