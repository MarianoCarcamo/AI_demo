---
name: rtl-generation
description: Write synthesizable ASIC RTL from a disciplined spec-to-microarchitecture flow. Use when implementing or modifying SystemVerilog, Verilog, or VHDL modules, especially when clocks, resets, valid/ready protocols, FIFOs, FSMs, datapaths, or bus interfaces are involved.
---

# RTL Generation

## Overview

Use this skill to keep RTL implementation deliberate: clarify the spec, propose microarchitecture, implement the smallest synthesizable change, and verify the behavior.

## Workflow

1. Restate the requested behavior in precise hardware terms.
2. List missing assumptions before editing: clock, reset, reset polarity, legal parameter ranges, latency, throughput, stall behavior, protocol ordering, and error behavior.
3. Propose microarchitecture before writing code.
4. Identify registers, FSM states, datapath operations, handshake equations, and reset values.
5. Explain corner cases: backpressure, simultaneous input/output, reset during activity, FIFO full/empty, boundary parameter values, and protocol violations.
6. Implement the minimal RTL change in the repo's existing style.
7. Prefer `logic`, `always_ff`, `always_comb`, complete defaults, explicit widths, and clear next-state logic.
8. Avoid inferred latches, unintended combinational loops, unsized constants where width matters, and non-synthesizable constructs in RTL.
9. Add or propose directed tests and assertions.
10. Run available lint/sim commands, starting with the smallest relevant target.
11. Finish with a short ASIC review of the implemented change.

## Project RTL Style

- Name module parameters with `P_` prefix.
- Name local parameters with `LP_` prefix.
- Name every flop with `_q` suffix, whether it is functional state, a delay element, or a pipeline register.
- Keep packed control parameters preferred when they describe related hardware choices, such as per-level pipeline placement.
- Declare unpacked arrays with explicit ranges, such as `[P_DEPTH-1:0]`, instead of size-only forms like `[P_DEPTH]`.

## Microarchitecture Checklist

- Clocks and reset style are explicit.
- Input and output protocols are named and described cycle by cycle.
- Internal state, valid bits, counters, pointers, and data registers have reset behavior.
- Ready/valid signals remain stable under backpressure.
- Parameter widths and counter rollover behavior are defined.
- FSM transitions have defaults and cover illegal or unused states.
- No CDC is introduced unless explicitly designed and verified.

## Output Expectations

When editing RTL, return:

- assumptions made;
- files changed;
- behavior added or changed;
- verification run or not run;
- remaining risks.

## Good Prompt

```text
Use $rtl-generation to implement a synthesizable SystemVerilog module. First propose microarchitecture and corner cases. After approval, edit RTL, add directed tests or SVA, run available checks, and summarize residual risks.
```
