# Research Notes: Multi-Agent Coding Systems

This is the condensed version of the "research every framework" phase the original
brief asked for. The honest finding, up front: most of what differentiates
Claude Code, Cursor, Aider, Cline, Devin, and the academic frameworks
(LangGraph, CrewAI, AutoGen, Swarm) is *harness and tooling*, not agent-role
creativity. The 25-agent "CEO/CTO/Principal Engineer" pattern shows up
constantly in public prompt libraries and is one of the least evidence-backed
ideas in this space. Below is what's actually load-bearing.

## What's real and reproducible

**Orchestrator-worker pattern.** Anthropic's own Research feature is built
this way: a lead agent plans and spawns 3-5 subagents in parallel, each with
its own context window and tools, returning condensed findings for the lead
to synthesize. This is the one pattern with a published production
case study behind it, and it's the backbone of this skill.

**Context isolation, not "more intelligence."** Subagents don't make Claude
smarter — they preserve the quality of context that already exists by moving
noisy exploration (file reads, greps, failed attempts) into a disposable
context window and returning only a summary. This is why a research-scout
subagent is worth having even on a single-developer task: it protects your
main context, it doesn't add capability.

**Tool restriction as a real safety mechanism.** Limiting a subagent to
`Read`/`Grep` (no `Write`/`Edit`/`Bash`) is a genuine, load-bearing design
choice used across the ecosystem — a doc-reviewer or security-reviewer that
literally cannot modify files is safer by construction, not just by
instruction.

**Parallel review, sequential implementation.** The one place the
Anthropic team explicitly recommends parallel subagents for coding is
review: running a style-checker, security-scanner, and test-coverage
subagent simultaneously on a finished piece of work, cutting review time
from minutes to seconds. They do not recommend parallelizing the writing
of interdependent code this way.

## What the evidence says NOT to do

**Don't default to multi-agent.** Anthropic's own applied guidance is
explicit: teams have spent months building elaborate multi-agent
architectures only to find that a better-prompted single agent matched
them. Multi-agent systems cost roughly 15x the tokens of a single chat
turn, and in Anthropic's internal benchmarking, token usage alone explained
about 80% of the performance variance — not clever role design, not
prompt phrasing, not agent count. Scale effort to task complexity, not to
how impressive the org chart looks.

**Coding is the wrong shape for wide fan-out.** The published guidance
draws the line explicitly: multi-agent excels at breadth-first problems
that decompose into independent parallel strands (survey research, broad
comparisons), and is *less* effective for tightly interdependent tasks —
and coding is named as the canonical example of a tightly interdependent
task. A codebase has shared state (types, call sites, invariants) that
parallel writers can't see each other change.

**Known early failure modes, from Anthropic's own postmortems:**
spawning dozens of subagents for simple queries, subagents scouring
endlessly for sources/context that don't exist, subagents distracting each
other with excessive status updates, and (more generally) redundant
duplicated work when subagents aren't given distinct, narrow mandates.
Their fix was not more agents or a fancier hierarchy — it was tighter
prompts that taught the orchestrator *when and how much* to delegate.

**No persistent shared memory.** A subagent's context starts fresh on
every invocation; the only channel from the parent is the prompt string,
and the parent only gets the subagent's final message back. Any design
that assumes agents "remember" prior turns, or negotiate live with each
other, doesn't match how the primitive actually works — which is why this
skill uses files (`PLAN.md`, `DECISIONS.md`) as the memory layer instead of
an in-model memory system.

## Where the "elite software company" idea breaks down specifically

A CEO/CTO/Principal-Engineer/Product-Strategist/Requirements-Analyst/
Security-Architect/Red-Team/QA/Performance/Reliability/Research/
Reflection/Critic/Documentation stack (20+ named roles) has three concrete
problems given the above:

1. Most of those roles have nothing independent to do — a "CEO Agent"
   reviewing a "CTO Agent's" architecture on a feature-sized coding task is
   two LLM calls debating each other with no new information between them,
   not real oversight. It looks like rigor and mostly adds latency and
   token cost.
2. Any role that touches the actual code (backend/frontend/database/API
   engineers "in parallel") hits the tightly-interdependent-task problem
   above: they can't see each other's edits, so you either serialize them
   anyway (in which case why are they separate agents) or you get
   integration conflicts a single agent wouldn't have created.
3. The "memory layer" (Working/Project/Architecture/Decision/Security/
   Lessons-Learned Memory, six separate stores) has no mechanism to exist,
   since subagents don't have durable memory at all — it would have to be
   simulated with files, at which point it's just... files, and six of
   them is more bookkeeping than most projects need.

None of this means multi-agent is useless for coding — it means the useful
slice is narrower than "simulate a company": plan once, implement
sequentially, and parallelize the genuinely independent review angles.
That's what `coding-agent-team` does.

## Sources

- Anthropic Engineering: "How we built our multi-agent research system"
  (anthropic.com/engineering/multi-agent-research-system)
- Anthropic/Claude blog: "When to use multi-agent systems (and when not
  to)" (claude.com/blog/building-multi-agent-systems-when-and-how-to-use-them)
- Claude Code / Agent SDK subagent docs (code.claude.com,
  docs.claude.com — subagent context isolation, tool restriction,
  Agent-tool prompt contract)
