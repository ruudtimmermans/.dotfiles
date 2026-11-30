---
name: Lighthouse Optimize
description: "Improve Lighthouse scores and Core Web Vitals in measured stages: baseline, analysis, plan, fix, re-measure."
disable-model-invocation: true
metadata:
  opencode/autoinvoke: false
---

Lighthouse is a lab run, and its score is not a ranking promise. The job is to move measured numbers with the smallest changes. Measuring, planning and fixing stay separate: `scout` measures, you analyse and plan, builders fix, a fresh `scout` re-measures.

## 1. Scope

Settle with the user, or state your assumption: the representative URLs (for example home, a listing, a detail page), mobile (default) or desktop, and the categories (performance by default). The same loop works for accessibility, SEO and best practices with `--only-categories`.

Target a production-like build. A SvelteKit app is measured with `npm run build` and `npm run preview`, not the dev server. A Laravel app is measured with built Vite assets (not HMR), `APP_DEBUG` off and no debug bar. Cache commands such as `php artisan config:cache` change local state, so tell the user which you ran and that `php artisan optimize:clear` undoes them.

## 2. Baseline

Send one `scout` to load `lighthouse-measure`. Give it the URLs, how each is served, and the labels (`home-before`). One scout runs them one at a time. Parallel Lighthouse runs distort each other.

## 3. Analyse (you)

1. Name the failing metric with the biggest user cost. For LCP, split it: server response, resource discovery, resource download, render delay. Fix the largest part.
2. Map each top audit to a cause in the code. Ask a `scout` where it comes from (layout, hero image, font faces, script tags, Vite chunks, nginx config) and for the closest existing pattern.

| Symptom | Likely cause | Direction |
| --- | --- | --- |
| Late or slow LCP image | lazy-loaded above the fold, no priority hint, oversized | eager load with `fetchpriority="high"`, right-sized `srcset`, explicit `width` and `height` |
| High server response time | N+1 queries, missing indexes, uncached expensive query, cold caches | `backend` plan, measured with `benchmark-checklist` |
| Render-blocking CSS or JS | one large stylesheet or script in the head | `defer`, split chunks, drop unused code |
| Layout shift | images without dimensions, late-injected banners, font swap | reserved space with dimensions or `aspect-ratio` |
| High blocking time | big bundles, heavy third-party scripts | code splitting, remove or defer third parties |
| Weak caching | static assets without long `Cache-Control`, no compression | hashed assets immutable, gzip or brotli in nginx |

## 4. Plan

- Pick the top 3 to 5 fixes by impact over effort, grouped into at most 3 slices by root cause, so each re-measure shows which change moved the number.
- Write the normal plan format. Each step names the expected audit or metric to move and the file to change. Backend steps (query, cache, index) go first, then markup and assets.
- Builders run their normal checks (build, tests, `browser-check`). They never run Lighthouse and never judge the score.
- Settle product choices with the user before planning them: removing or replacing a hero video, dropping a third-party tool, changing fonts or brand imagery.
- Changes to HTTP or response caching get `blast-radius` first. A page that varies per user must never be cached publicly.
- Adding a dependency or changing nginx or Docker config needs the user's approval.

## 5. Fix and re-measure

Send the builders. After each slice, send a **fresh** `scout` with the same URLs, preset, run count and build mode, using the `-after` label. Compare medians and ranges. A change inside the run-to-run range is no measurable change, so apply `benchmark-checklist` question 5. Stop after 3 slices, or when the target is met, and list what remains.

## 6. Report

A before and after table with medians and ranges, what changed, what is left and why, and a note that lab results differ from real-user (field) data. Never boost a score by serving different content to Lighthouse, hiding content, or removing accessibility features.
