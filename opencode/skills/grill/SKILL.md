---
name: Grill
description: Interview the user about a plan or feature until every decision is settled, before any planning or code. Use it when the goal leaves decisions open that a cheap builder can't make, or when the user types @grill.
disable-model-invocation: true
metadata:
  opencode/autoinvoke: false
---

Interview the user until you share an understanding of what to build. Builders are cheap executors that can't decide, so every open decision you leave here becomes a `blocked` loop later.

Treat the work as a **design tree**: each decision branches into the decisions that hang off it.

## Rounds

The **frontier** is every decision whose prerequisites are settled. Ask the whole frontier in one round, then wait for the answers.

Format each question like this, worded so "yes" accepts your recommendation:

```
**Q1 - <title>**: <question, with options when there are any>
Recommended: <your answer and why>
```

A question that depends on another open question in the same round belongs to a later round. After each round, recompute the frontier and ask the next.

## Facts are yours, decisions are the user's

Look facts up yourself: use `scout` for code, schema and docs questions. Ask the user only for decisions. Don't block on a lookup: ask every frontier question that doesn't depend on it, and fold the answer in when `scout` reports.

## Finish

You're done when the frontier is empty and nothing is silently assumed. Then:

1. Restate the goal in one sentence.
2. List the decisions made, one line each.
3. Wait for the user's confirmation before you plan or delegate.
