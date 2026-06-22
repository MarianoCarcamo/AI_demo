---
name: assertion-writing
description: Write or review SystemVerilog Assertions for ASIC RTL. Use when adding SVA for valid/ready protocols, reset behavior, data stability, ordering, FIFOs, FSMs, X checks, coverage, or formal/simulation guardrails.
---

# Assertion Writing

## Overview

Use this skill to create useful SVA that encode real design intent without overconstraining the implementation.

## Workflow

1. Identify the clock and disable condition for each assertion.
2. State the design intent in plain language before writing SVA.
3. Classify each assertion as safety, liveness, reset, protocol, data integrity, X check, or coverage.
4. Prefer simple properties with descriptive names and actionable error messages.
5. Avoid assertions that depend on internal implementation unless the user wants white-box checks.
6. Avoid overconstraining legal stalls, bubbles, reset behavior, or parameterized depths.
7. Add cover properties for important legal scenarios when useful.
8. Place assertions according to repo style: bound module, checker module, interface, or guarded inline RTL.

## Common Assertion Patterns

Ready/valid stability:

```systemverilog
property p_data_stable_while_stalled;
  @(posedge clk_i) disable iff (!rst_ni)
    out_valid_o && !out_ready_i |=> out_valid_o && $stable(out_data_o);
endproperty
```

Reset valid clear:

```systemverilog
property p_valid_clears_on_reset;
  @(posedge clk_i)
    !rst_ni |=> !out_valid_o;
endproperty
```

No unknown control after reset:

```systemverilog
property p_no_x_on_controls;
  @(posedge clk_i) disable iff (!rst_ni)
    !$isunknown({in_valid_i, in_ready_o, out_valid_o, out_ready_i});
endproperty
```

## Output Expectations

For each assertion, return:

- the intent it checks;
- whether it is black-box or white-box;
- where it should live;
- any assumptions it makes;
- what bug class it catches.

## Good Prompt

```text
Use $assertion-writing to propose SVA for this ready/valid block. Cover reset, data stability under backpressure, no loss, no duplication, and useful cover properties.
```
