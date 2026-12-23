#!/bin/sh
# Runs difftest on the three targets and keeps what each one printed, for the post The referee.
#
#   sh docs/devlog/data/the_referee/targets.sh
#
# Writes targets.txt beside this file: one line per line printed, `target|line`.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
cd "$root"
out="$here/targets.txt"
: > "$out"
nim r --hints:off tools/difftest.nim | sed 's/^/nim|/' >> "$out"
sh tools/nimonytest.sh tools/difftest.nim 2>/dev/null | grep '^difftest' | sed 's/^/nimony|/' >> "$out"
nim js --hints:off -d:nodejs -r tools/difftest.nim | sed 's/^/js|/' >> "$out"
cat "$out"
