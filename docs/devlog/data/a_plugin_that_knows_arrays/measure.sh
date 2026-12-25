#!/bin/sh
# Counts, checks and times for the post *A plugin that knows arrays*: builds everything with build.sh,
# runs it, and writes counts.txt (what each formula makes), toy.txt (the toy vectors), edges.txt (the
# expressions a loop could get wrong), suite.txt (the library's own tests with the plugin on by default),
# faults.txt (what Nimony does wrong after any plugin), compile.json (seconds) and measured.json (nanoseconds). Prints ERROR when the plugin changes a bit of
# any answer. Takes about an hour, most of it for the compile times. Run by hand on a quiet machine: the page reads the files.
#   sh docs/devlog/data/a_plugin_that_knows_arrays/measure.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
work=$(mktemp -d)
sh build.sh "$work"
for k in plain handed shared; do echo "# $k"; "$work/toy/toy_$k"; done > toy.txt
"$work/now/edges_nimony" > "$work/edges.now"
for which in asked always; do
  "$work/$which/edges_nimony" > "$work/edges.$which"
  grep -v "^one loop" "$work/edges.$which" | diff "$work/edges.now" - || echo "ERROR the plugin changed what edges.nim prints ($which)"
  grep -q "^one loop" "$work/edges.$which" || echo "ERROR edges.nim did not reach its end ($which)"
done
cp "$work/edges.always" edges.txt
"$work/before/counts_nim" > "$work/before.txt"
"$work/now/counts_nim" > "$work/nim.txt"
"$work/now/counts_nimony" > "$work/nimony.txt"
"$work/asked/counts_nimony" > "$work/asked.txt"
"$work/always/counts_nimony" | cmp - "$work/asked.txt" || echo "ERROR on by default is not as asked for"
python3 - "$work" > counts.txt <<'END'
import sys
work = sys.argv[1]
def read(name): return {line.split()[0]: line.split() for line in open(f"{work}/{name}.txt")}
print("# The arrays each formula makes: before the step No temporaries (- for a formula that is newer), today by")
print("# Nim 2, today by Nimony, with the plugin; then the expressions that ran in one loop, those that could")
print("# not, how many operations each loop did, and why the others were not loops. By measure.sh.")
before, nim, nimony, joined = (read(name) for name in ("before", "nim", "nimony", "asked"))
assert nim.keys() == nimony.keys() == joined.keys()
for name, j in joined.items():
    if nimony[name][4] != j[4]: print("ERROR the plugin changed the bits of", name, file=sys.stderr)
    why = j[6].strip(",") if len(j) > 6 else "-"
    print(name, before[name][1] if name in before else "-", nim[name][1], nimony[name][1], j[1], j[2], j[3], j[5].strip(",-") or "-", why)
END
# the library's own tests, as they are, on the copy where `Array` carries the plugin
{ echo "# tests/all.nim by Nimony, on the library with the plugin on by default. By measure.sh."
  (cd "$work/always/tests" && nimony c -r --path:"$work/always/src" all.nim 2>&1 | tail -1); } > suite.txt
grep -q "^ok" suite.txt || echo "ERROR the library's tests fail with the plugin"
mkdir "$work/faults" && cp same.nim empty.nim untyped.nim "$work/faults/"
(cd "$work/faults"
 echo "# Two programs, as they are and read by a plugin that changes nothing (same.nim). By measure.sh."
 for program in empty untyped; do for how in "" -d:read; do
   echo "$program | ${how:-as it is} | $(nimony c -r $how $program.nim 2>&1 | grep -v "^FAIL\|^nifmake\|assertions.nim" | head -1)"
 done; done) > faults.txt
python3 compile_times.py "$work" > compile.json
# Five passes that take turns, so that a slow minute of the machine is nobody's: the fastest counts.
for pass in 1 2 3 4 5; do
  "$work/now/bench_nimony" > "$work/nimony.$pass"
  "$work/asked/bench_nimony" > "$work/joined.$pass"
  uv run --quiet numpy_bench.py > "$work/numpy.$pass"
done
machine="$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')"
python3 - "$work" "$machine" > measured.json <<'END'
import json, sys
work, machine = sys.argv[1:]
def fastest(name):
    passes = [json.load(open(f"{work}/{name}.{k}"))["sizes"] for k in (1, 2, 3, 4, 5)]
    return [{key: min(p[at][key] for p in passes) for key in row} for at, row in enumerate(passes[0])]
about = ("Measured once by measure.sh on the machine named in `machine`. Nanoseconds per item, the fastest of 45 rounds "
         "of at least 10 ms each, in five passes that take turns. Times move from machine to machine: read the ratios.")
print("{\n" + f'  "about": {json.dumps(about)},\n  "machine": {json.dumps(machine)},')
print(",\n".join(f'  "{name}": {json.dumps(fastest(name))}' for name in ("nimony", "joined", "numpy")) + "\n}")
END
rm -rf "$work"
