#!/usr/bin/env bash
# Installs the coding-agent-team skill + subagents into whichever AI coding
# agent tool directories exist in the current project (or globally with -g).
#
# Usage:
#   ./install.sh          # install into any tool dirs found in the current project
#   ./install.sh -g        # also install into global (user-wide) tool dirs
#   ./install.sh --global  # same as -g
#
# Safe to re-run: it overwrites its own previously-copied files, not
# anything else you have in those directories.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_SRC="$SCRIPT_DIR/coding-agent-team"
GLOBAL=false

for arg in "$@"; do
  case "$arg" in
    -g|--global) GLOBAL=true ;;
    *) echo "Unknown argument: $arg" >&2; exit 1 ;;
  esac
done

installed_any=false

log() { echo "  -> $1"; }
section() { echo ""; echo "$1"; }

# --- Claude Code ---
install_claude_code() {
  local skills_dir="$1" agents_dir="$2" label="$3"
  mkdir -p "$skills_dir" "$agents_dir"
  cp -r "$SKILL_SRC"/* "$skills_dir/" 2>/dev/null || true
  rm -rf "$skills_dir/opencode-agents"
  cp "$SKILL_SRC"/agents/*.md "$agents_dir/"
  section "Claude Code ($label):"
  log "skill  -> $skills_dir"
  log "agents -> $agents_dir"
  installed_any=true
}

if [ -d ".claude" ] || [ "$GLOBAL" = true ]; then
  if [ "$GLOBAL" = true ]; then
    install_claude_code "$HOME/.claude/skills/coding-agent-team" "$HOME/.claude/agents" "global"
  fi
  if [ -d ".claude" ]; then
    install_claude_code ".claude/skills/coding-agent-team" ".claude/agents" "project"
  fi
fi

# --- Cursor ---
install_cursor() {
  local agents_dir="$1" label="$2"
  mkdir -p "$agents_dir"
  cp "$SKILL_SRC"/agents/*.md "$agents_dir/"
  section "Cursor ($label):"
  log "agents -> $agents_dir"
  echo "     Note: verify Cursor's current subagent frontmatter schema — see"
  echo "     coding-agent-team/references/tool-compatibility.md"
  installed_any=true
}

if [ -d ".cursor" ]; then
  install_cursor ".cursor/agents" "project"
fi

# --- OpenCode ---
install_opencode() {
  local skills_dir="$1" agents_dir="$2" label="$3"
  mkdir -p "$skills_dir" "$agents_dir"
  cp -r "$SKILL_SRC"/* "$skills_dir/" 2>/dev/null || true
  rm -rf "$skills_dir/opencode-agents"
  cp "$SKILL_SRC"/opencode-agents/*.md "$agents_dir/"
  section "OpenCode ($label):"
  log "skill  -> $skills_dir"
  log "agents -> $agents_dir"
  installed_any=true
}

if [ -d ".opencode" ] || [ "$GLOBAL" = true ]; then
  if [ "$GLOBAL" = true ]; then
    install_opencode "$HOME/.config/opencode/skills/coding-agent-team" "$HOME/.config/opencode/agents" "global"
  fi
  if [ -d ".opencode" ]; then
    install_opencode ".opencode/skills/coding-agent-team" ".opencode/agents" "project"
  fi
fi

# --- Antigravity ---
install_antigravity() {
  local skills_dir="$1" label="$2"
  mkdir -p "$skills_dir"
  cp -r "$SKILL_SRC"/* "$skills_dir/" 2>/dev/null || true
  rm -rf "$skills_dir/opencode-agents"
  section "Antigravity ($label):"
  log "skill -> $skills_dir"
  installed_any=true
}

if [ -d ".agents" ] || [ "$GLOBAL" = true ]; then
  if [ "$GLOBAL" = true ]; then
    install_antigravity "$HOME/.gemini/config/skills/coding-agent-team" "global"
  fi
  if [ -d ".agents" ]; then
    install_antigravity ".agents/skills/coding-agent-team" "project"
  fi
fi

# --- AGENTS.md (Codex CLI, and shared fallback for everyone else) ---
if [ ! -f "AGENTS.md" ]; then
  cp "$SCRIPT_DIR/AGENTS.md" "AGENTS.md"
  section "AGENTS.md:"
  log "copied to project root (Codex CLI, Cursor, OpenCode, Antigravity, and most other tools read this natively)"
  installed_any=true
else
  section "AGENTS.md:"
  log "already exists at project root — not overwriting. Merge coding-agent-team's AGENTS.md manually if you want its workflow section."
fi

if [ "$installed_any" = false ]; then
  echo "No recognized tool directories found (.claude, .cursor, .opencode, .agents)."
  echo "Run with -g/--global to install into your user-wide config directories instead,"
  echo "or create the relevant directory first (e.g. 'mkdir .claude') and re-run."
  echo "See coding-agent-team/references/tool-compatibility.md for manual install paths."
  exit 0
fi

echo ""
echo "Done. See coding-agent-team/references/tool-compatibility.md for details"
echo "on what's native vs. adapted per tool, and coding-agent-team/SKILL.md for"
echo "the workflow itself."
