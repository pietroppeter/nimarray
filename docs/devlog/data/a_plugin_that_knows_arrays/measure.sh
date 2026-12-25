#!/bin/sh
# Counts and times for the post *A plugin that knows arrays*: builds everything with build.sh (about a
# minute and a half), runs it, and writes counts.txt (what each formula makes), toy.txt (the toy vectors), edges.txt
# (the expressions a loop could get wrong) and measured.json (nanoseconds). Fails when the plugin
# changes a bit of any answer. Run by hand on a quiet machine: the page reads the files.
#   sh docs/devlog/data/a_plugin_that_knows_arrays/measure.sh
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
sh build.sh "$work"
for k in plain handed shared; do echo "# $k"; "$work/toy/toy_$k"; done > toy.txt
"$work/now/edges_nimony" > "$work/edges.now"
"$work/joined/edges_nimony" > "$work/edges.joined"
grep -v "^one loop" "$work/edges.joined" | diff "$work/edges.now" - || echo "ERROR the plugin changed what edges.nim prints"
grep -q "^one loop" "$work/edges.joined" || echo "ERROR edges.nim did not reach its end"
cp "$work/edges.joined" edges.txt
"$work/before/counts_nim" > "$work/before.txt"
"$work/now/counts_nim" > "$work/nim.txt"
"$work/now/counts_nimony" > "$work/nimony.txt"
"$work/joined/counts_nimony" > "$work/joined.txt"
python3 - "$work" > counts.txt <<'END'
import sys
work = sys.argv[1]
def read(name): return [line.split() for line in open(f"{work}/{name}.txt")]
print("# The arrays each formula makes: before the step No temporaries, today by Nim 2, today by Nimony, with")
print("# the plugin; then the expressions that ran in one loop, those that could not, how many operations each")
print("# loop did, and why the others were not loops. By measure.sh.")
for before, nim, nimony, joined in zip(read("before"), read("nim"), read("nimony"), read("joined"), strict=True):
    assert before[0] == nim[0] == nimony[0] == joined[0]
    if nimony[4] != joined[4]: print("ERROR the plugin changed the bits of", joined[0], file=sys.stderr)
    why = joined[6].strip(",") if len(joined) > 6 else "-"
    print(joined[0], before[1], nim[1], nimony[1], joined[1], joined[2], joined[3], joined[5].strip(",-") or "-", why)
END
# Five passes that take turns, so that a slow minute of the machine is nobody's: the fastest counts.
for pass in 1 2 3 4 5; do
  "$work/now/bench_nim" > "$work/nim.$pass"
  "$work/now/bench_nimony" > "$work/nimony.$pass"
  "$work/joined/bench_nimony" > "$work/joined.$pass"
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
print(",\n".join(f'  "{name}": {json.dumps(fastest(name))}' for name in ("nim", "nimony", "joined", "numpy")) + "\n}")
END
rm -rf "$work"
