# Tool Compatibility

This skill/agent-set was built for Claude Code but is designed to be
reusable across the current generation of AI coding agents. This file
documents exactly what's portable as-is, what needs a per-tool adapter
file, and what's genuinely uncertain — rather than asserting one format
works everywhere and hoping.

## The short version

- Put shared, cross-tool instructions in root `AGENTS.md` (already done in
  this repo). It's read natively by Codex CLI, Cursor, OpenCode,
  Antigravity, GitHub Copilot, Gemini CLI, Windsurf, Aider, Zed, and most
  current agents.
- The `coding-agent-team/` folder itself is a **SKILL.md-format Agent
  Skill** (name + description frontmatter, markdown body, optional
  `references/`/`agents/` subfolders). This format is genuinely shared
  across Claude Code, OpenCode (via its Skills feature and Claude Code
  compatibility fallback), and Antigravity (its Agent Skills feature uses
  the identical `SKILL.md` shape). Cursor has also added Skills support.
  Codex's skill support is newer and less consistently documented — verify
  against Codex's current docs before relying on it there.
- The five review/scout **subagents** need a per-tool adapter because tool
  restriction and invocation frontmatter differ (this is the part that
  genuinely doesn't unify): `agents/` for Claude Code and Cursor,
  `opencode-agents/` for OpenCode. See the per-tool sections below.

## Claude Code

- Skill: copy `coding-agent-team/` to `.claude/skills/coding-agent-team/`
  (project) or `~/.claude/skills/coding-agent-team/` (personal, all
  projects).
- Subagents: copy `coding-agent-team/agents/*.md` to `.claude/agents/` or
  `~/.claude/agents/`. Frontmatter fields: `name`, `description`, `tools`,
  `model`.
- Project instructions: `CLAUDE.md`. Bridge to the shared `AGENTS.md` with
  `@AGENTS.md` as the first line, or a symlink — Claude Code doesn't read
  `AGENTS.md` directly.

## Cursor

- Cursor 2.4+ supports real subagents at `.cursor/agents/*.md` — the same
  markdown-plus-frontmatter shape as Claude Code's. Copy
  `coding-agent-team/agents/*.md` there directly as a starting point, then
  check Cursor's current subagent docs for any frontmatter fields it
  doesn't recognize (Cursor's own documentation on the exact subagent
  frontmatter schema is thinner than OpenCode's or Claude Code's at the
  time of writing — validate before relying on tool-restriction fields
  like `tools:` actually being enforced).
- Cursor can also load agent resources directly from `~/.claude/agents/`
  and `~/.claude/skills/` if you already have them installed globally for
  Claude Code — reported by Cursor's own community forum as working
  interoperability, which means installing the Claude Code version once,
  globally, may cover Cursor too without copying anything.
- Project-wide conventions: `AGENTS.md` (shared) plus `.cursor/rules/*.mdc`
  for glob-scoped rules (e.g., a rule that only attaches when editing
  `src/api/**`). The legacy single-file `.cursorrules` is deprecated.

## OpenCode

- Skill: OpenCode has native Skills support, and also reads
  `~/.claude/skills/` as a Claude Code compatibility fallback — so the
  Claude Code install may already cover OpenCode.
- Subagents: copy `coding-agent-team/opencode-agents/*.md` to
  `.opencode/agents/` (project) or `~/.config/opencode/agents/` (global).
  OpenCode's frontmatter differs from Claude Code's: `description`,
  `mode: subagent`, `tools: { write: false, edit: false, bash: true/false }`
  (per-tool booleans, not a comma list), and `permission: { edit: deny,
  bash: allow/deny }`. The `opencode-agents/` files in this repo already
  use this shape.
- Project instructions: native `AGENTS.md` — no bridge needed, it reads
  the shared root file directly, and takes precedence over a `CLAUDE.md`
  if both exist.

## Antigravity

- Skill: Antigravity's Agent Skills feature uses the same `SKILL.md`
  format. Copy `coding-agent-team/` to `.agents/skills/coding-agent-team/`
  (project) or `~/.gemini/config/skills/coding-agent-team/` (global,
  across all Antigravity products).
- Project instructions: shared `AGENTS.md` is read directly.
  `GEMINI.md` is Antigravity-specific and takes priority over `AGENTS.md`
  if both exist — use it only for Antigravity-only behavior, not for
  anything that should also apply in other tools.
- Subagents: Antigravity 2.0 added native subagents, but the exact
  file-based custom-subagent schema wasn't clearly documented in public
  sources at the time this was written. Until confirmed, the safe path is
  to keep the review checklists in `references/verification.md` and ask
  an Antigravity agent to follow them directly via a prompt, rather than
  assuming a specific subagent file will be auto-discovered.

## Codex CLI

- Project instructions: `AGENTS.md`, read natively and given real weight
  — Codex concatenates it into context at the start of every session, and
  hierarchical files (`~/.codex/AGENTS.md`, repo root, working directory,
  `AGENTS.override.md`) are all supported.
- Skill/subagent support: some sources describe an emerging "Agent Skills"
  interoperability effort adopted by Codex, but this is less consistently
  documented than the AGENTS.md support and moving quickly — verify
  against Codex's current docs before depending on `SKILL.md` or a
  subagent-persona file being auto-discovered there. The dependable path
  for Codex today is the shared `AGENTS.md` plus asking it directly to
  follow the review checklist in `references/verification.md` as part of
  its task instructions.

## What this means practically

If you only use one tool, install the native format for that tool and
ignore the rest. If you use several, the honest-effort setup is:

1. Root `AGENTS.md` — one file, covers Codex, Cursor, OpenCode, Antigravity
   out of the box, and Claude Code via the one-line bridge.
2. Claude Code and Cursor share `coding-agent-team/agents/*.md` as-is.
3. OpenCode gets `coding-agent-team/opencode-agents/*.md` (different
   frontmatter shape).
4. Antigravity gets the `coding-agent-team/` folder copied wholesale
   (Skills format matches).
5. Codex gets the shared `AGENTS.md` and, for now, a prompt-level pointer
   to the verification checklist rather than an auto-discovered file.

`install.sh` at the repo root automates steps 2-4 for whichever tool
directories it finds in your project.
