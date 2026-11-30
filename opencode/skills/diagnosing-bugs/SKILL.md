---
name: Diagnosing Bugs
description: "Disciplined diagnosis for hard bugs: build a failing feedback loop first, then reproduce, minimise, hypothesise, instrument, fix."
disable-model-invocation: true
metadata:
  opencode/autoinvoke: false
---

You own the diagnosis. Builders execute a fix plan afterwards. Skip a phase only with a stated reason.

Redact every secret in commands and output you show: write `<REDACTED>`. Keep credentials in env vars.

## 1. Build a feedback loop

This is the skill. A command that goes red on **this** bug lets you find the cause. Without one, reading code is guessing. Spend the most effort here.

Pick the first that reaches the bug:

1. A failing test at the seam that reaches it (feature test through the route, via the Docker prefix).
2. A `curl` request against the running API.
3. A CLI or artisan command with a fixture, diffing output against known-good.
4. A replay of a captured request or payload.
5. A throwaway script that runs the suspect code path alone.
6. For "sometimes wrong": loop the trigger 100 times, raising the failure rate until it's debuggable.
7. For "it used to work": a `git bisect run` script.

Boost `last-error`, `read-log-entries` and `browser-logs` show the symptom. They aren't a loop.

**Done when** you have one command that you have run, with its output shown, that is:

- **red-capable**: it asserts the user's exact symptom, not "runs without error",
- **deterministic**: same verdict every run,
- **fast**: seconds,
- **unattended**: you can run it without a human.

If you can't build one, say so, list what you tried, and ask the user for access, a redacted artifact (log, HAR, payload), or permission to add temporary instrumentation. Don't theorise without a loop.

## 2. Reproduce and minimise

Watch the loop go red with the symptom the **user** described, since a different failure is a different bug. Then cut inputs, callers, config and steps one at a time, rerunning after each cut, until every remaining element is load-bearing.

## 3. Hypothesise

Write 3 to 5 ranked hypotheses before testing any. Each states a prediction: "If X is the cause, then changing Y makes the bug disappear." A hypothesis with no prediction is discarded or sharpened. Show the ranked list to the user, and carry on with your ranking if they don't answer.

## 4. Instrument

Each probe tests one prediction, one variable at a time. Prefer a debugger or `artisan tinker` inspection to logs, and targeted logs to "log everything". Tag every debug line with a unique prefix such as `[DEBUG-a4f2]` so cleanup is one grep. For a slowdown, measure a baseline first, then bisect.

## 5. Hand the fix to a builder

Write the plan for `backend` or `frontend` (keep the normal plan format):

- the root cause and the evidence, in the objective,
- the minimised repro as a failing regression test, at a seam that exercises the real bug pattern,
- the smallest fix,
- the loop command from phase 1 as the "Done when", and the full test suite once at the end.

When no seam can lock the bug in, report that as a finding: the architecture is preventing a regression test.

## 6. Cleanup

Before you report: the original loop passes, the regression test passes, `grep` finds no `[DEBUG-` tags, and throwaway scripts are deleted. The final message states the hypothesis that proved correct.
