---
name: rtl-review
description: Review ASIC RTL for functional correctness, synthesizability, reset behavior, CDC/RDC risk, protocol bugs, X-propagation, timing assumptions, and missing tests. Use for SystemVerilog, Verilog, VHDL, RTL diffs, or design reviews.
---

# RTL Review

## Overview

Use this skill to review RTL like a senior ASIC design reviewer. Prioritize real bugs and tapeout risks over style comments.

## Review Workflow

1. Identify clocks, resets, interfaces, parameters, generated blocks, and protocol assumptions.
2. Inspect reset coverage for state, valid bits, counters, pointers, FSMs, and outputs.
3. Check synthesizability: complete assignments, no unintended latches, no combinational loops, explicit widths, legal procedural assignments, and no simulation-only constructs in RTL.
4. Check protocol correctness: valid/ready stability, backpressure, data ordering, no loss, no duplication, no illegal response sequencing.
5. Check FSM safety: default transitions, unreachable states, illegal state handling, one-hot encoding assumptions if used.
6. Check CDC/RDC risk: signals crossing domains, async reset deassertion, pulse crossings, reconvergence.
7. Check X-propagation and uninitialized state.
8. Check timing assumptions: long combinational paths, inferred priority chains, multicycle or false-path assumptions.
9. Check verification: directed tests, assertions, coverage, reset tests, backpressure tests, boundary parameter tests.
10. Return findings first, ordered by severity, with file and line references when available.

## Severity

- Critical: likely functional bug, data loss, deadlock, unsafe CDC/RDC, or synthesis mismatch.
- High: realistic corner-case failure, reset hazard, protocol violation, or missing verification for changed behavior.
- Medium: maintainability or robustness issue that could hide bugs.
- Low: style or clarity issue with limited behavioral risk.

## Output Format

Lead with findings. For each finding include:

- severity;
- file and line;
- specific risk;
- suggested minimal fix or test.

If no issues are found, say that clearly and mention remaining test gaps or residual risk.

## Good Prompt

```text
Use $rtl-review to review this change as ASIC RTL. Focus on correctness, reset, CDC/RDC, X-propagation, protocol behavior, synthesis, timing assumptions, and missing tests.
```
