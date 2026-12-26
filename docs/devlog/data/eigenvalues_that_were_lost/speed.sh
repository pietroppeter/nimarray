#!/bin/sh
# Writes speed.txt and before.txt: speed.nim on the library of the commit before the step and on this one, in turns, the smallest of six; and what asked.nim
# prints on the old one. The programs are built outside the repository, whose nim.cfg would put its own library first.
set -eu
here=$(cd "$(dirname "$0")" && pwd); root=$(cd "$here/../../../.." && pwd); t=$(mktemp -d)
git -C "$root" worktree add -q --detach "$t/before" dfa0e36
cp "$here/speed.nim" "$here/asked.nim" "$t/"; cd "$t"
nim c --hints:off -d:release --path:"$t/before/src" --nimcache:"$t/c1" -o:"$t/old" speed.nim
nim c --hints:off -d:release --path:"$root/src" --nimcache:"$t/c2" -o:"$t/new" speed.nim
for k in 1 2 3; do ./old >> old.txt; ./new >> new.txt; ./new >> new.txt; ./old >> old.txt; done
least() { awk '{k=$1" "$2; if (!(k in m)) {o[++n]=k; m[k]=$3} else if ($3+0<m[k]+0) m[k]=$3} END {for(i=1;i<=n;i++) print o[i], m[o[i]]}' "$1"; }
least old.txt > a; least new.txt > b
{ echo "columns function before after"; paste -d' ' a b | cut -d' ' -f1-3,6; } > "$here/speed.txt"
nim r --hints:off --path:"$t/before/src" --nimcache:"$t/c3" asked.nim > "$here/before.txt"
git -C "$root" worktree remove --force "$t/before"
