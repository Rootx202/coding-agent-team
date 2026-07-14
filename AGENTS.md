# AGENTS.md

Shared instructions for any AI coding agent working in a project that uses
the `coding-agent-team` skill/agent-set. Read natively by Codex CLI, Cursor,
OpenCode, Antigravity, GitHub Copilot, Gemini CLI, Windsurf, Aider, Zed, and
most other current coding agents. Claude Code reads `CLAUDE.md` instead —
see the bridge note at the bottom.

## Project workflow this repo expects

1. **Plan before implementing.** Write or update `PLAN.md` at the project
   root: scope, architecture decisions, task breakdown, explicit non-goals.
   This file is the durable memory for this task — agents/subagents don't
   share memory with each other, so anything they need has to be in a file
   or in the prompt they're given.
2. **Implement sequentially.** Don't fan out the actual writing of
   interdependent code across parallel agents — shared state (types, call
   sites, invariants) breaks when parallel writers can't see each other's
   edits. This is a documented failure mode, not a style preference.
3. **Review in parallel, once there's a real diff.** Security, test
   coverage, code quality, and (if relevant) performance are independent
   angles on a *finished* piece of work — that's the one place parallel
   agents genuinely help here. See `coding-agent-team/SKILL.md` and
   `coding-agent-team/references/workflow.md` for the full process and
   `coding-agent-team/agents/` for ready-made review personas.
4. **Don't call it done on vibes.** Use the concrete gate in
   `coding-agent-team/references/verification.md`: tests passing, no
   unresolved HIGH/CRITICAL findings, lint clean.

## Before spawning any subagent/parallel task

Ask: is this task small and well-scoped? → don't bother, just do it.
Does it have genuinely independent review angles worth checking separately?
→ parallelize the *review*, not the writing. Full checklist in
`coding-agent-team/SKILL.md`, Step 0.

## Build/test commands

Fill this in per-project — this file intentionally doesn't hardcode a stack
so it can sit at the root of any repo that installs this skill:

```
# build: <fill in>
# test:  <fill in>
# lint:  <fill in>
```

## For Claude Code users

Claude Code reads `CLAUDE.md`, not `AGENTS.md`. Bridge it with either:

```bash
echo '@AGENTS.md' > CLAUDE.md
```

or a symlink:

```bash
ln -s AGENTS.md CLAUDE.md
```

Claude Code additionally gets the full `coding-agent-team` Skill (loaded
from `.claude/skills/coding-agent-team/`) and native subagents (from
`.claude/agents/`) — see `README.md` for install paths per tool.
