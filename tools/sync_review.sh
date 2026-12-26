#!/bin/sh
# Copies the review mode again from tabelline (docs/review.nim, docs/assets/review.js), where
# it lives until it moves to nimib. The copies here have one change that tabelline's may not have
# yet: a reader sees "Page revision", not "Version", and a page can name its library (AGENTS.md,
# Review mode). While tabelline lacks it, this script stops and copies nothing.
#
#   sh tools/sync_review.sh            # tabelline's main
#   sh tools/sync_review.sh <commit>
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
ref="${1:-main}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git init -q "$tmp"
git -C "$tmp" remote add origin https://github.com/pietroppeter/tabelline
git -C "$tmp" fetch -q --depth 1 origin "$ref"
git -C "$tmp" -c advice.detachedHead=false checkout -q FETCH_HEAD
if ! grep -q "'Page revision '" "$tmp/docs/assets/review.js" ||
   ! grep -q "data-library" "$tmp/docs/review.nim" ||
   ! grep -q "function sectionNumber" "$tmp/docs/assets/review.js"; then
  echo "not synced: tabelline ($ref) does not have the page revision, the library's name and the numbers of sections and figures yet." >&2
  echo "Copying it would undo them here: add them to tabelline first (AGENTS.md, Review mode)." >&2
  exit 1
fi
cp "$tmp/docs/review.nim" "$here/docs/review.nim"
cp "$tmp/docs/assets/review.js" "$here/docs/assets/review.js"
git -C "$tmp" rev-parse HEAD > "$here/docs/assets/REVIEW_VERSION"
echo "review mode from tabelline $(cut -c1-7 "$here/docs/assets/REVIEW_VERSION"): rebuild the pages (nim r docs/all.nim)"
