#!/bin/sh
# Run Lighthouse 3 times against one URL, then print the compact summary.
# Usage: run.sh <url> <label> <categories> [extra lighthouse flags...]
#   categories: comma-separated, for example performance or performance,seo
#   extra flags: for example --preset=desktop
# Runs are sequential on purpose: parallel runs distort each other.

set -eu
[ "$#" -ge 3 ] || { echo "usage: run.sh <url> <label> <categories> [lighthouse flags...]" >&2; exit 2; }
command -v lighthouse >/dev/null 2>&1 || { echo "lighthouse CLI not found (npm i -g lighthouse)" >&2; exit 1; }

url=$1
label=$2
cats=$3
shift 3

here=$(dirname "$0")
out_dir=${TMPDIR:-/tmp}
out_dir=${out_dir%/}
files=""
for n in 1 2 3; do
  f="$out_dir/lh-$label-$n.json"
  lighthouse "$url" --quiet --chrome-flags="--headless" --only-categories="$cats" \
    --output=json --output-path="$f" "$@"
  files="$files $f"
done

# shellcheck disable=SC2086
echo "reports: $out_dir/lh-$label-*.json" >&2
sh "$here/summarize.sh" $files
