---
name: Blast Radius
description: "Find what a change could break beyond its diff, and prove the one fact it is safe because of by running real code."
disable-model-invocation: true
metadata:
  opencode/autoinvoke: false
---

Callers are one grep away. The job is the breakage grep won't show. A convincing write-up proves nothing, so find the one or two facts the safety depends on and run code to prove them.

## How sure are you

For each fact the change's safety rests on, get it as far down this ladder as is cheap, and say where it stopped.

1. You said so. Worthless alone.
2. You pointed at a real `path:line`, or the library's own source.
3. You walked the failure step by step and it never reaches.
4. You ran it: a test, a tinker script or a request that fails loudly if you're wrong.
5. You reproduced it in the running app.

## Steps

1. Read the change: symbols added, changed or deleted, and what now behaves differently, including what the diff doesn't spell out.
2. Find the one fact it is safe because of (for example "this only touches rows that are already soft-deleted"). If it holds, most risks clear at once. Spend your effort here.
3. Look where grep stops:
   - Laravel: model events and observers, queued jobs with serialized payloads already in the queue, scheduled commands, policies and gates, factories and seeders, config or route caches, columns read by raw queries or other apps, API JSON consumed by the front end.
   - Front end: shared components and stores, the shape of `load` data, Blade partials included from other views, query strings and URLs other pages link to.
   - Library behavior: read its source at the pinned version.
4. Rate each risk with a real chance and a real cost. List risks you confirmed separately from risks you checked and cleared. Cite real `path:line` evidence, and never invent a caller.
5. Prove the one fact with a run, through the Docker prefix for PHP. Paste the output.

Send a `scout` to do the wide searching, and keep the judgment yourself.

## Output

- **What it does**, including the non-obvious part.
- **The one fact it is safe because of**, the ladder step you reached, and the proof. Write "unproven" when you couldn't prove it.
- **Risks**: how it breaks, `path:line`, likelihood and cost, how to check.
- **Cleared**: what you checked and why it's fine.
- **Put in the plan**: the cheapest test or repro that catches the real breakage, as a step and a "Done when" command for the builder.
