---
name: coding-agent-team
description: Orchestrates a small, real team of Claude Code subagents for non-trivial coding tasks — plan first, implement sequentially, then run independent review passes (security, tests, code quality) in parallel on the finished diff. Use this whenever the user asks to "build a full system," wants a multi-agent or agent-team workflow for coding, asks for a code review with multiple angles (security + performance + style), or explicitly mentions orchestrating agents, subagent teams, or wants an elite-engineering-team style process for a feature or app. Also use it to decide whether a task needs subagents at all — many "multi-agent" requests are better served by a single well-scoped agent, and this skill includes that judgment call.
---

# Coding Agent Team

A grounded orchestrator-worker skill for Claude Code, built from how subagents actually behave (isolated context, no shared memory, one prompt in, one summary out) rather than a fictional corporate org chart. It intentionally does NOT model a 25-agent software company — that pattern looks impressive on paper and fails in practice for exactly the reasons in `references/research-notes.md`. Read that file if you want the "why," or the user asked for the research/comparative-analysis part of a multi-agent design task.

## Core design decision (read this first)

Anthropic's own engineering write-ups are blunt about this: multi-agent architectures win on **breadth-first, independently-parallelizable** work, and are **actively worse than a single well-prompted agent on tightly-coupled work like writing a coherent codebase** — because subagents can't see each other's in-progress edits, decisions, or half-finished abstractions. Coordination overhead and ~15x token cost only pay off when the split is real.

So this skill only parallelizes the parts of coding that are genuinely independent — **review passes over a finished diff** — and keeps **implementation sequential**, done by the main agent (you), not farmed out.

## Step 0 — Decide if subagents are warranted at all

Before spawning anything, check:

- Is the task small/well-scoped (a function, a bugfix, a single file)? → **No subagents.** Just do it. Spinning up a review team for a 20-line fix wastes tokens and time.
- Does the task have genuinely independent review angles (security, test coverage, style/architecture) worth checking separately? → Subagents help at the **review** stage only.
- Does the task require exploring a large, unfamiliar codebase before you can plan? → A single **research/scout subagent** (see below) can do that exploration in an isolated context so it doesn't bloat yours — this is legitimate context management, not "more agents = better."
- Is the user asking for parallel implementation of unrelated modules (e.g., a frontend and a backend with a frozen API contract between them)? → This is the one case where parallel *implementation* subagents can work, because the interface is fixed and the pieces truly don't depend on each other's internals.

If none of these apply, tell the user directly that a single-agent pass is the better (cheaper, more coherent) choice, and do that instead. This is the "brutal honesty over theater" default.

## Workflow

Full detail in `references/workflow.md`. Summary:

1. **Plan** — write `PLAN.md` to disk: scope, architecture decisions, task breakdown, explicit non-goals. This file *is* the shared memory — subagents have none of their own, so anything they need must be in the prompt you give them or in a file you tell them to read.
2. **Implement** — sequentially, in the main conversation. Use a `research-scout` subagent (see `agents/research-scout.md`) only to explore/summarize large areas of an existing codebase without polluting your context — never to write the actual code.
3. **Parallel review** — once there's a concrete diff, spawn the review subagents in `agents/` simultaneously via the Agent tool: `security-reviewer`, `test-coverage`, `code-reviewer`, and `performance-reviewer` if performance matters for this task. Each gets read-only or narrowly-scoped tools and returns a short, structured findings list — not prose essays.
4. **Fix** — main agent triages and applies fixes. Don't let subagents edit code directly during review; they report, you decide, per the same logic Anthropic uses for their CitationAgent (separate the finding pass from the decision pass).
5. **Verification gate** — see `references/verification.md` for concrete, checkable stop conditions (tests green, no unresolved HIGH/CRITICAL security findings, lint clean). Don't declare done on vibes.

## Setting up the subagents

Copy the relevant files from `agents/` into the project's `.claude/agents/` directory (or `~/.claude/agents/` for reuse across projects). Each is a real Claude Code subagent file — YAML frontmatter (`name`, `description`, `tools`) plus a system prompt — not a roleplay character. Install only the ones the task actually needs; an idle `performance-reviewer` costs nothing, but don't invoke it on a task with no performance dimension.

To run them: use the Agent tool (or `@agent-name` in interactive Claude Code) once the diff is ready, e.g. "run security-reviewer, test-coverage, and code-reviewer in parallel on the current diff."

## Memory and context rules (the part most multi-agent designs get wrong)

- Subagents start with a **fresh, empty context** every invocation. The *only* thing that reaches them is the prompt string you pass via the Agent tool. If a subagent needs to know which files changed, which decisions were already made, or what "done" means for this task, put it in the prompt or point it at `PLAN.md` / the diff — don't assume it inherited anything.
- There is no cross-subagent communication. If two subagents need to agree on something, that negotiation happens through you (the orchestrator), synthesizing their returned findings — mirroring Anthropic's lead-agent/citation-agent split, not a agent "debate" over a shared channel.
- Keep state in files (`PLAN.md`, `DECISIONS.md`, `REVIEW_FINDINGS.md`), not in an imagined in-model "memory system." Files are the only durable memory subagents and future sessions actually have.

## Failure modes this skill defends against

Grounded in Anthropic's documented failures building their own multi-agent system, not hypothetical ones:

- **Over-spawning**: a subagent (or you) creating a review team for a trivial change. → Step 0 gate above.
- **Redundant work**: two review subagents independently re-deriving the same context because neither was told what the other already knows. → Give each subagent a narrow, distinct mandate in its prompt (security-reviewer isn't told to also check style).
- **Silent context loss**: assuming a subagent "remembers" earlier conversation. → Explicit prompt-string contract, above.
- **Vague completion**: agents (or the user) declaring victory without a checkable gate. → `references/verification.md`.
- **Cost blindness**: parallel subagents are convenient but not free — each is a full Claude call. Reserve them for tasks where the review actually needs multiple angles.

## Using this outside Claude Code

The `agents/*.md` files use Claude Code's subagent frontmatter. If you're
working in Cursor, OpenCode, Antigravity, or Codex CLI instead, read
`references/tool-compatibility.md` first — it documents exactly what's
portable as-is (this SKILL.md format itself, in most of those tools) versus
what needs a per-tool adapter (the subagent frontmatter, which differs by
tool), sourced rather than assumed. `opencode-agents/*.md` is the
OpenCode-flavored version of the same five subagents.

## Reference files

- `references/research-notes.md` — condensed, sourced findings on real multi-agent frameworks and why the "elite software company" pattern under-delivers for coding specifically. Read this if the user wants the comparative-analysis / gap-analysis writeup itself.
- `references/workflow.md` — full phase-by-phase workflow with example prompts for each stage.
- `references/verification.md` — the concrete verification gate checklist.
- `references/tool-compatibility.md` — what's portable vs. what needs an adapter across Claude Code, Cursor, OpenCode, Antigravity, and Codex CLI.
- `agents/*.md` — ready-to-copy Claude Code / Cursor subagent definitions (security-reviewer, test-coverage, code-reviewer, performance-reviewer, research-scout).
- `opencode-agents/*.md` — the same five subagents in OpenCode's frontmatter shape.
