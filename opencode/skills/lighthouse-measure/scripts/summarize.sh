#!/bin/sh
# Condense Lighthouse JSON reports into a compact summary.
# Usage: summarize.sh report1.json [report2.json ...]
# One report: its summary. Several reports (repeat runs of the same page): per-metric medians and ranges.
# Audit ids are read from the report, never hard-coded, because Lighthouse 13 renamed many of them.

set -eu
[ "$#" -ge 1 ] || { echo "usage: summarize.sh report.json [more.json ...]" >&2; exit 2; }
command -v jq >/dev/null 2>&1 || { echo "jq is required" >&2; exit 1; }

jq -c -s '
  def median: sort | if length == 0 then null else .[(length/2|floor)] end;
  def rng: sort | if length == 0 then null else [.[0], .[-1]] end;
  def metric($r; $id): ($r.audits[$id].numericValue // null);
  def ids: ["first-contentful-paint","largest-contentful-paint","total-blocking-time","cumulative-layout-shift","speed-index"];

  . as $runs
  | {
      url: ($runs[0].finalDisplayedUrl // $runs[0].requestedUrl),
      lighthouse: $runs[0].lighthouseVersion,
      form_factor: ($runs[0].configSettings.formFactor // null),
      runs: ($runs | length),
      scores: (
        [$runs[0].categories | keys[]] as $cats
        | [ $cats[] as $c
            | { ($c): { median: ([$runs[] | (.categories[$c].score // empty) | . * 100] | median),
                        range: ([$runs[] | (.categories[$c].score // empty) | . * 100] | rng) } } ]
        | add // {}
      ),
      metrics: (
        [ ids[] as $id
          | { ($id): { median: ([$runs[] | metric(.; $id) | select(. != null)] | median),
                       range: ([$runs[] | metric(.; $id) | select(. != null)] | rng) } } ]
        | add
      ),
      lcp_element: (
        [$runs[0].audits[] | select(.id | test("lcp.*element|largest-contentful-paint-element"))
         | .details.items[0]? // empty
         | (.items[0]?.node? // .node? // empty)
         | {selector: .selector, snippet: (.snippet | .[0:160])}] | .[0] // null
      ),
      worst_audits: (
        [ $runs[0].audits[]
          | select(.score != null and .score < 0.9 and .scoreDisplayMode != "informative" and .scoreDisplayMode != "notApplicable")
          | select(([.id] | inside(ids)) | not)
          | { id, title, value: (.displayValue // null),
              savings_ms: (.details.overallSavingsMs // null),
              savings_bytes: (.details.overallSavingsBytes // null) } ]
        | sort_by(-(.savings_ms // 0), -(.savings_bytes // 0))
        | .[:12]
      )
    }
' "$@"
