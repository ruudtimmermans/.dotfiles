---
name: Lighthouse Measure
description: "Run Lighthouse against a URL three times and return a compact baseline with medians and ranges."
disable-model-invocation: true
metadata:
  opencode/autoinvoke: false
---

You measure and report numbers. You don't interpret them or fix anything.

Needs Node 22 or newer, Chrome, the `lighthouse` CLI and `jq`. When one is missing, report which and stop. Don't install anything.

## Before you run

- The lead gives you the URL(s), how each is served, mobile or desktop, and which categories. A dev server (`vite dev`, HMR, `npm run dev`) gives misleading numbers. When a URL looks like one, say so in your report.
- Mobile is the default. Add `--preset=desktop` only when asked. Use the `performance` category only, unless the lead names others.

## Run

One command runs the URL 3 times, one after another (parallel runs slow each other down), and prints the summary. Use a short label such as `home-before`. The categories argument is comma-separated:

```sh
sh <this skill's directory>/scripts/run.sh <url> <label> performance
sh <this skill's directory>/scripts/run.sh <url> <label> performance,seo --preset=desktop
```

The summary has score and metric medians with ranges, the LCP element, and the audits with the biggest savings. The raw reports stay in `$TMPDIR` (or `/tmp`) as `lh-<label>-1..3.json`. The command prints their path on stderr.

## Report (at most 200 words per URL)

- URL, form factor, Lighthouse version, run count, how it was served.
- Score median and range. LCP, FCP, TBT, CLS and Speed Index as median and range.
- The LCP element (selector and snippet).
- The top 5 `worst_audits`: id, title, savings.
- When the performance score range spans more than 10 points, write "noisy", check that nothing else is loading the machine, and run once more.

Never paste raw JSON. When the lead asks for detail on one audit, `grep -n` its id in a report file and read that section.
