---
name: sim-log-debug
description: Debug ASIC simulation logs and regression failures. Use when reading simulator output, UVM logs, assertion failures, waveform-derived traces, compile/elaboration errors, or failing tests to identify the primary root cause and minimal fix.
---

# Simulation Log Debug

## Overview

Use this skill to triage simulation failures without getting distracted by cascaded errors.

## Workflow

1. Identify the command, test name, seed, simulator, compile/elab/sim phase, and first failing timestamp.
2. Find the first error or assertion failure. Treat later errors as possibly cascaded until proven independent.
3. Classify the failure: compile, elaboration, runtime fatal, assertion, scoreboard mismatch, timeout, X-propagation, protocol violation, or environment issue.
4. Trace backward from the first failure to the earliest suspicious transaction, reset event, X source, handshake stall, or scoreboard expectation.
5. Separate DUT candidates from testbench candidates.
6. Propose the minimal experiment to confirm root cause: rerun one seed, add one assertion, inspect one signal group, or add one focused log.
7. Patch only the smallest necessary source change when asked to fix.
8. Rerun the smallest relevant test if commands are available.

## Triage Heuristics

- For UVM logs, search around `UVM_FATAL`, `UVM_ERROR`, `ASSERT`, `mismatch`, `timeout`, and `X`.
- For compile errors, inspect the first syntax/type error before later parser noise.
- For scoreboards, compare expected transaction creation time against observed transaction time.
- For timeouts, inspect reset release, clock activity, ready/valid progress, and objections.
- For X issues, trace reset coverage, uninitialized memories, case defaults, and invalid FSM states.
- For random failures, preserve seed and reduce to the smallest reproducer.

## Output Expectations

Return:

- likely primary failure;
- why later errors are or are not cascaded;
- files or modules implicated;
- minimal confirmation step;
- minimal fix if enough evidence exists.

## Good Prompt

```text
Use $sim-log-debug on this regression log. Identify the first meaningful failure, separate cascaded errors, and propose the minimal fix or next debug experiment.
```
