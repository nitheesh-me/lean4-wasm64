#!/usr/bin/env bash
# Runs every file here with the official Lean and with the browser build, and compares the output.
#   run.sh <official toolchain dir> <browser build dir> <output dir>
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
official="$1" browser="$2" out="$3"
runner="$here/../../wasm64-build/js/node-runner.mjs"
mkdir -p "$out/work"
status=0
for file in "$here"/*.lean; do
  name="$(basename "$file" .lean)"
  cp "$file" "$out/work/"
  (cd "$here" && "$official/bin/lean" "$name.lean") > "$out/$name.official.txt" 2>&1 || true
  # The browser build never exits by itself, so it gets a fixed time.
  timeout --signal=KILL 300 node --stack-size=8192 "$runner" --artifact "$browser" --work "$out/work" \
    -- "/work/$name.lean" > "$out/$name.raw.txt" 2> "$out/$name.stderr.txt" || true
  sed -e "s#^/work/##" "$out/$name.raw.txt" | grep -v '^\[' > "$out/$name.browser.txt" || true
  if diff "$out/$name.official.txt" "$out/$name.browser.txt" > "$out/$name.diff.txt"; then
    echo "$name: same output, $(wc -l < "$out/$name.official.txt") lines"
  else
    echo "$name: DIFFERENT"; cat "$out/$name.diff.txt"; status=1
  fi
done
rm -r "$out/work"
exit $status
