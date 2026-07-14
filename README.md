# coding-agent-team

An AI-coding-agent skill/agent-set that orchestrates a small, real
subagent team for coding tasks — built from how these tools' subagents
actually behave (isolated context, no shared memory, one prompt in, one
summary out), not a fictional "AI software company" org chart. Works
across Claude Code, Cursor, OpenCode, Antigravity, and Codex CLI.

## Why not a full "AI engineering team" with 20 named roles?

Anthropic's own write-up on their multi-agent Research system is direct
about this: multi-agent architectures win on tasks that genuinely
decompose into independent parallel work, and lose to a single
well-prompted agent on tightly interdependent work — and coding is named
as the canonical example of a tightly interdependent task, because a
codebase has shared state (types, call sites, invariants) that parallel
writers can't see each other change. Anthropic's own teams spent months
building elaborate agent hierarchies only to find a better-prompted single
agent matched them, at roughly 1/15th the token cost.

On top of that, subagents in every one of these tools start with an empty
context on every invocation and have no channel to negotiate with each
other. A design with a "Debate Loop" between named executive agents, or
six separate in-model memory stores, doesn't map onto anything that
actually exists in these runtimes — it's roleplay, not architecture.

## What's actually in this repo

- **Sequential implementation** — the main agent writes the code; nothing
  is fanned out across parallel writers.
- **Parallel review only**, once there's a finished diff — this is the one
  pattern explicitly recommended for coding: `security-reviewer`,
  `test-coverage`, `code-reviewer`, and `performance-reviewer` (only when
  performance is actually relevant), each with restricted tool access and
  a non-overlapping mandate.
- **`research-scout`** — a subagent for exploring an unfamiliar codebase
  in an isolated context before planning, without polluting the main
  conversation. Legitimate use of subagents (context isolation), not a
  claim of added intelligence.
- **Files as memory** (`PLAN.md`, review findings) instead of an imagined
  in-model memory system, because files are the only durable state a
  subagent actually has access to.
- **A concrete verification gate** — tests green, no unresolved
  HIGH/CRITICAL findings — instead of "all the agents said it looks good."
- **A Step 0 gate** that tells you when *not* to use subagents at all —
  most tasks shouldn't.

## Multi-tool support

Every claim about tool behavior below is sourced in
`coding-agent-team/references/tool-compatibility.md` — read that file for
the full detail and caveats; this is the summary.

| Tool | Skill format | Subagents | Project instructions |
|---|---|---|---|
| **Claude Code** | `.claude/skills/coding-agent-team/` | `.claude/agents/*.md` | `CLAUDE.md` (bridge to `AGENTS.md` with `@AGENTS.md`) |
| **Cursor** (2.4+) | Skills support added | `.cursor/agents/*.md` (same shape as Claude Code) | `AGENTS.md` native + `.cursor/rules/*.mdc` for glob-scoped rules |
| **OpenCode** | native Skills, or fallback to `~/.claude/skills/` | `.opencode/agents/*.md` (different frontmatter — see `opencode-agents/`) | `AGENTS.md` native |
| **Antigravity** | `.agents/skills/coding-agent-team/` (same `SKILL.md` format) | not yet confirmed as a stable file format — see compatibility notes | `AGENTS.md` native, `GEMINI.md` for Antigravity-only overrides |
| **Codex CLI** | not consistently documented yet | not a confirmed primitive | `AGENTS.md` native, with real weight (loaded into every session) |

### Quick install

```bash
git clone https://github.com/Rootx202/coding-agent-team.git
cd coding-agent-team
./install.sh          # installs into whichever tool dirs exist in your current project
./install.sh --global # also installs into your user-wide config dirs
```

The script only touches the tool directories it finds (`.claude`,
`.cursor`, `.opencode`, `.agents`) and always drops a root `AGENTS.md` if
one doesn't already exist. It's safe to re-run.

### Manual install

See `coding-agent-team/references/tool-compatibility.md` for exact paths
and frontmatter differences per tool if you'd rather copy files by hand or
your setup doesn't match the script's assumptions.

## Repository structure

```
.
├── README.md
├── LICENSE
├── AGENTS.md                      # shared, cross-tool project instructions
├── install.sh                     # auto-installs into whichever tool dirs exist
└── coding-agent-team/
    ├── SKILL.md                   # main skill file (Claude Code / OpenCode / Antigravity / Cursor Skills)
    ├── agents/                    # Claude Code + Cursor subagent format
    │   ├── security-reviewer.md
    │   ├── test-coverage.md
    │   ├── code-reviewer.md
    │   ├── performance-reviewer.md
    │   └── research-scout.md
    ├── opencode-agents/           # same 5 subagents, OpenCode's frontmatter shape
    │   └── ...
    └── references/
        ├── research-notes.md      # full sourced research findings
        ├── workflow.md            # phase-by-phase workflow detail
        ├── verification.md        # the done/not-done gate
        └── tool-compatibility.md  # what's portable vs. adapted, per tool, with sources
```

## Sources

Full citations in `coding-agent-team/references/research-notes.md` and
`coding-agent-team/references/tool-compatibility.md`. Primary ones:

- Anthropic Engineering — "How we built our multi-agent research system"
- Claude/Anthropic blog — "When to use multi-agent systems (and when not
  to)"
- Official docs for Claude Code / Agent SDK subagents, Cursor rules and
  agents, OpenCode agents and rules, Antigravity Skills, and Codex CLI
  AGENTS.md support

## License

MIT — use it, modify it, redistribute it freely.
