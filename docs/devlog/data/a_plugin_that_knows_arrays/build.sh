#!/bin/sh
# Builds what the post *A plugin that knows arrays* counts and times, into the folder given: bench.nim and
# counts.nim on nimarray before and after the step *No temporaries*, by Nim 2 and by Nimony, and by
# Nimony with the plugin joined.nim. Each on a copy of src/: the counter `arraysMade` is added to
# all, and doors.nim to the one of today. Called by measure.sh.
set -eu
work=$1
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
before=98fda48        # the last commit before the step
mkdir -p "$work/before" "$work/now"
git -C "$root" archive $before src formulas tools/referee.nim | tar x -C "$work/before"
cp -r "$root/src" "$root/formulas" "$work/now/"
mkdir "$work/now/tools" && cp "$root/tools/referee.nim" "$work/now/tools/"
cat "$here/doors.nim" >> "$work/now/src/nimarray/backends/cpu.nim"
for which in before now; do
  cd "$work/$which"
  # one line more in the one procedure that asks for an array's memory; a number is not counted
  python3 - src/nimarray/backends/cpu.nim <<'END'
import sys
path = sys.argv[1]
text = open(path).read()
head = "proc newBuffer(dtype: DType; n: int): Buffer {.canFail.} =\n  ## A buffer for `n` items of the dtype.\n"
assert text.count(head) == 1
counted = "var arraysMade* {.threadvar.}: int\n\n" + head + "  if n > 1: arraysMade = arraysMade + 1\n"
open(path, "w").write(text.replace(head, counted))
END
  cp formulas/formulas.nim tools/referee.nim "$here"/counts.nim "$here"/bench.nim "$here"/edges.nim .
  cp "$root/reference/formulas.nim" formulas_values.nim
  cp "$here/../how_array_loops_get_fast/timing.nim" .
done
cp -r "$work/now" "$work/joined"
cd "$work/joined"
cp "$here/joined.nim" "$here/onepass.nim" .
sed -i 's/^import nimarray$/import nimarray, onepass\noneLoop()/' formulas.nim
(cd "$work/before" && nim c --hints:off --warnings:off -d:release --path:src --nimcache:c -o:counts_nim counts.nim) &
for program in counts bench; do
  (cd "$work/now" && nim c --hints:off --warnings:off -d:release --path:src --nimcache:c_$program -o:${program}_nim $program.nim) &
done
wait
# Nimony shares a folder between the programs of a directory: one after the other in each
for which in now joined; do
  (cd "$work/$which"
   for program in edges counts bench; do
     nimony c -d:release $([ $which = joined ] && echo -d:joined) --path:src -o:${program}_nimony $program.nim > $program.log 2>&1 || { echo "ERROR $which $program"; tail -5 $program.log; }
   done) &
done
mkdir "$work/toy" && cp "$here"/*vec.nim "$here"/vecbody.nim "$here"/toy*.nim "$here"/overfirst.nim "$work/toy/"
(cd "$work/toy" && for k in plain handed shared; do nimony c -o:toy_$k toy_$k.nim > $k.log 2>&1 || { echo "ERROR toy $k"; tail -5 $k.log; }; done) &
wait
