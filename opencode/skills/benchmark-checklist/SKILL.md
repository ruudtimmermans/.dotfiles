---
name: Benchmark Checklist
description: "Vet a performance measurement before you report a speedup or regression or act on it."
disable-model-invocation: true
metadata:
  opencode/autoinvoke: false
---

Use this when you or a builder produce a number: a query count, a response time, a before and after. Answer each question with evidence from a run, not a guess from the code.

For a ballpark the user asked for, one run is enough. Still check questions 4 and 7, and say it was one run.

## Before you run

- Write the claim you expect to make in the words you'd ship ("the posts index is 40% faster at p50 on 10k rows").
- Read the measuring script and note what it times, counts and ignores.
- Check that nothing else is loading the machine or the Docker containers.

## Questions

1. **Why not double?** Name the limiter: query count, a slow query, serialization, PHP time, I/O, or the load generator. For queries, log them (`DB::listen` or the query log) and read `EXPLAIN` output. If a change didn't move the number, the limiter explains why.
2. **Was each side tuned?** Both sides run the way production runs: caches (config, route, opcache) as warm or cold as production, the same data volume and indexes, the same versions. A limiter that is a setting (a missing index, a debug build, a query per row) means that side is untuned. Tune it and measure again.
3. **Did it break limits?** Do the arithmetic. Removing a piece that takes 10% of the run makes the run at most about 11% faster. A result past a limit measured something other than the work, such as a cache or a no-op.
4. **Did it error?** Count failures and non-success responses, and check the output is correct, not just present.
5. **Does it reproduce?** At least 5 runs per side, alternating (A, B, A, B), reporting the median and the range. A gap smaller than the run-to-run variation is no measurable difference.
6. **Does it matter?** Measure the end-to-end path a user waits on, and report any micro result as a share of the whole.
7. **Did the work happen?** Confirm the timed region did the work: the request reached the route, the rows were read, the result was used. A lazy collection nobody iterates, a cached response, or a timeout produces numbers for work that never ran.

## Report

- Lead with the verdict: faster, slower, no measurable difference, or inconclusive.
- Give the number with unit, run count, range and limiter. For example: "p50 410 ms to 240 ms, median of 7 runs per side, range 232 to 251 ms, bound by an N+1 on `comments`."
- Call it inconclusive when you can't name the limiter, a side ran untuned, or you couldn't check questions 4 and 7. Name the gap.
