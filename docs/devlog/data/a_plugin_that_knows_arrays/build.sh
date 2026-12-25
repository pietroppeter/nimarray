#!/bin/sh
# Builds what the post *A plugin that knows arrays* counts, times and checks, into the folder given. Each
# folder there has a copy of the library, its tests, and the programs of this folder:
#   before   the library before the step *No temporaries* (only counts.nim, by Nim 2)
#   now      the library as it is
#   asked    with the plugin joined.nim, which a module asks for with `oneLoop()`
#   always   with the plugin on by default: the type `Array` carries always.nim
# Every copy counts the arrays it makes (`arraysMade`). Called by measure.sh.
set -eu
work=$1
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
before=98fda48        # the last commit before the step
mkdir -p "$work/before" "$work/now"
git -C "$root" cat-file -e $before 2>/dev/null || git -C "$root" fetch -q --depth 1 origin $before
git -C "$root" archive $before src formulas tools/referee.nim | tar x -C "$work/before"
(cd "$root" && git ls-files src formulas tests tools/*.nim reference guide docs/data | tar c -T -) | tar x -C "$work/now"
for which in before now; do
  cd "$work/$which"
  # two lines more in the one procedure that asks for an array's memory; a number is not counted
  python3 - src/nimarray/backends/cpu.nim <<'END'
import re, sys
path = sys.argv[1]
text = open(path).read()
head = re.compile(r"proc newBuffer\(dtype: DType; n: int.*\n  ## .*\n")
assert len(head.findall(text)) == 1
counted = lambda m: "var arraysMade* {.threadvar.}: int\n\n" + m.group(0) + "  if n > 1: arraysMade = arraysMade + 1\n"
open(path, "w").write(head.sub(counted, text))
END
  cp formulas/formulas.nim tools/referee.nim "$here"/counts.nim "$here"/bench.nim "$here"/edges.nim "$here"/operands.nim .
  cp "$root/reference/formulas.nim" formulas_values.nim
  cp "$here/../how_array_loops_get_fast/timing.nim" .
done

# the plugin, for the modules that ask
cp -r "$work/now" "$work/asked"
cd "$work/asked"
cat "$here/doors.nim" >> src/nimarray/backends/cpu.nim
cp "$here/onepass.nim" "$here/oneloop.nim" src/nimarray/
cp "$here/joined.nim" src/nimarray/compat/plugins/
cp -r "$work/asked" "$work/always"
sed -i 's/^import nimarray$/import nimarray, nimarray\/oneloop\noneLoop()/' formulas.nim bench.nim edges.nim

# the plugin, for everybody: `Array` carries it, but in the copy of the library inside the plugin
cd "$work/always"
cp "$here/always.nim" src/nimarray/compat/plugins/
sed -i 's/ brackets, random\]/ brackets, random, onepass, oneloop]/' src/nimarray.nim
python3 - src/nimarray/compat/backendsbody.nim <<'END'
import sys
path = sys.argv[1]
text = open(path).read()
start, end = text.index('code.add "\\n  Array* = ref object'), text.index('request(code, list, "nameAt')
carried = r'''var fields = " = ref object\n    case bk: Backend\n"
i = 0
while i < total:
  fields.add filled("of $K: $f: $T", nth(list, i), 6)
  i = i + 1
code.add "\nwhen defined(nimony) and not defined(nimonyPlugin):\n" &
  "  type Array* {.plugin: \"nimarray/compat/plugins/always\".}" & fields & "else:\n  type Array*" & fields

'''
open(path, "w").write(text[:start] + carried + text[end:])
END

(cd "$work/before" && nim c --hints:off --warnings:off -d:release --path:src --nimcache:c -o:counts_nim counts.nim) &
(cd "$work/now" && nim c --hints:off --warnings:off -d:release --path:src --nimcache:c -o:counts_nim counts.nim) &
wait
# Nimony shares a folder between the programs of a directory: one after the other in each
for which in now asked always; do
  (cd "$work/$which"
   for program in edges counts bench; do
     how=$([ $which = now ] || { [ $program = bench ] || echo -d:counted; })
     nimony c -d:release $how --path:src -o:${program}_nimony $program.nim > $program.log 2>&1 || { echo "ERROR $which $program"; grep -m5 Error $program.log; }
   done) &
done
mkdir "$work/toy" && cp "$here"/*vec.nim "$here"/vecbody.nim "$here"/toy*.nim "$here"/overfirst.nim "$work/toy/"
(cd "$work/toy" && for k in plain handed shared; do nimony c -o:toy_$k toy_$k.nim > $k.log 2>&1 || { echo "ERROR toy $k"; tail -5 $k.log; }; done) &
wait
