# Codex Operating Guide for This ASIC Repo

## Project Context

This repository is intended for VLSI ASIC work. Treat functional correctness, synthesizability, reset behavior, clock-domain intent, CDC/RDC risk, timing assumptions, and verification coverage as first-class concerns.

## Default Working Style

1. Inspect the existing repo structure before proposing changes.
2. Prefer small, reviewable diffs.
3. Do not change RTL behavior unless the task explicitly asks for it.
4. Preserve clock, reset, and protocol assumptions.
5. Call out every assumption about clocks, resets, CDC, bus protocols, latency, throughput, and valid parameter ranges.
6. When modifying RTL, update or propose tests and assertions.
7. Run the smallest relevant simulation, lint, or formatting command when available.
8. Separate source files from generated reports and logs. Do not edit generated reports as source.

## Suggested Repository Layout

- `rtl/`: synthesizable RTL only.
- `tb/`: testbenches, UVM components, BFMs, monitors, scoreboards.
- `sim/`: simulation scripts, filelists, regression configs.
- `synth/`: synthesis scripts and synthesis reports.
- `constraints/`: SDC, timing exceptions, clock definitions.
- `docs/`: specs, architecture notes, interface docs, assumptions.
- `.agents/skills/`: project-local Codex skills that describe repeatable ASIC workflows.
- `.codex/agents/`: project-local custom agent role definitions.

## RTL Generation Policy

When asked to write RTL:

1. Restate the spec and identify missing assumptions before editing.
2. Propose microarchitecture first: registers, FSMs, datapath, ready/valid equations, reset state, stall behavior, and corner cases.
3. Prefer simple synthesizable SystemVerilog.
4. Use `logic`, `always_ff`, and `always_comb` where appropriate.
5. Provide complete combinational defaults.
6. Avoid inferred latches, unintended combinational loops, unsized constants where width matters, and simulation-only constructs in synthesizable RTL.
7. Preserve reset polarity and clock-domain intent.
8. Add or propose directed tests and SVA for the behavior changed.
9. Finish with an ASIC-style review: reset, CDC/RDC, X-propagation, synthesis, timing assumptions, protocol correctness, and coverage gaps.

## Review Policy

For reviews, lead with findings ordered by severity. Include file and line references when available. Focus on:

- functional correctness;
- synthesizability;
- reset behavior;
- valid/ready or bus protocol correctness;
- CDC/RDC risks;
- X-propagation and uninitialized state;
- timing assumptions and constraints impact;
- tests, assertions, and coverage gaps.

## Useful Prompts

```text
Use $rtl-generation to implement this module. First restate the spec and propose microarchitecture; do not edit until the assumptions are clear.
```

```text
Use $rtl-review to review this RTL change like a senior ASIC reviewer. Return findings by severity with file and line references.
```

```text
Use subagents: rtl_reviewer, verification_agent, synthesis_lint_agent, and sta_constraints_agent. Review this branch in parallel and consolidate findings.
```

```text
Use $sim-log-debug to inspect this simulation failure. Separate the primary error from cascaded failures and propose the minimal fix.
```

