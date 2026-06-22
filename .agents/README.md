# Project Agents and Skills

This folder holds editable project-local guidance for Codex.

- `skills/rtl-generation`: spec -> microarchitecture -> RTL -> tests/assertions -> checks.
- `skills/rtl-review`: ASIC RTL review checklist.
- `skills/sim-log-debug`: simulation and regression log triage.
- `skills/assertion-writing`: SVA workflow and patterns.

Custom role agents live in `.codex/agents/`.

Useful prompt:

```text
Use subagents: rtl_reviewer, verification_agent, synthesis_lint_agent, and sta_constraints_agent. Review this branch in parallel and consolidate findings.
```
