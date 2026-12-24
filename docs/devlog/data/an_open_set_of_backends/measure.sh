#!/bin/sh
# Times bench.nim against the library before the step (a checkout of the commit given, or of
# origin/main) and after it, alone and with the backend tally added, on C, on JavaScript and
# on Nimony (there with -d:nimarrayStop, so that the program needs no try). Five runs of each, taking turns, so that a noisy minute falls on all of them.
# Writes measured.json; the post reads it. Run by hand, from anywhere:
#   sh docs/devlog/data/an_open_set_of_backends/measure.sh [commit before the step]
set -eu
cd "$(dirname "$0")"
root=$(cd ../../../.. && pwd)
before=${1:-origin/main}
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
tmp=$(mktemp -d)
git -C "$root" worktree add -q --detach "$tmp/before" "$before"
flags() {
  case $1 in
    before) echo "$2:$tmp/before/src" ;;
    after) echo "$2:$root/src" ;;
    open) echo "$2:$root/src $2:$root/tests/outside -d:nimarrayBackends=tally" ;;
  esac
}
for v in before after open; do
  nim c --hints:off --warnings:off -d:release $(flags $v -p) -o:"$tmp/c_$v" bench.nim
  nim js --hints:off --warnings:off -d:release -d:nodejs $(flags $v -p) -o:"$tmp/js_$v.js" bench.nim
  mkdir "$tmp/ny_$v" && cp bench.nim "$tmp/ny_$v/" &&
    (cd "$tmp/ny_$v" && nimony c -d:release -d:nimarrayStop $(flags $v --path) bench.nim >/dev/null 2>&1 && find nimcache -type f -name bench -perm -u+x | head -1 > exe)
done
{
  echo '{'
  echo '  "about": "Nanoseconds per call, the fastest of 7 rounds, five runs of each build taking turns, by measure.sh. add4 adds two arrays of 4 float64, sum1000 sums an array of 1000. before is the library before the step, after is the library after it, open is the library after it built with -d:nimarrayBackends=tally. They move from machine to machine and from minute to minute: read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores, $(uname -sm), Nim $(nim --version | head -1 | cut -d' ' -f4), Node $(node --version), Nimony $(grep '^NIMONY=' "$root/reference/PIN" | cut -c8-14), $(date -u +'%d %B %Y')\","
  echo "  \"before\": \"$(git -C "$root" rev-parse --short "$before")\","
  echo '  "runs": ['
  first=1
  for run in 1 2 3 4 5; do
    for v in before after open; do
      for t in c js nimony; do
        case $t in
          c) out=$("$tmp/c_$v") ;;
          js) out=$(node "$tmp/js_$v.js") ;;
          nimony) out=$("$tmp/ny_$v/$(cat "$tmp/ny_$v/exe")") ;;
        esac
        [ $first = 1 ] || echo ','
        first=0
        printf '    {"build": "%s", "target": "%s", "ns": %s}' "$v" "$t" "$out"
      done
    done
  done
  echo
  echo '  ]'
  echo '}'
} > measured.json
git -C "$root" worktree remove --force "$tmp/before"
rm -rf "$tmp"
python3 -m json.tool measured.json > /dev/null && echo "wrote measured.json"
