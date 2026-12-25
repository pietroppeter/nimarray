#!/bin/sh
# Takes every timing and every count of the post *A matrix product that fits the cache* and writes measured.json. One thread
# everywhere. About four minutes, by hand, on a quiet machine with an Intel or AMD processor: the page reads the file and
# times nothing. Needs valgrind, node, uv.
#   sh docs/devlog/data/a_product_that_fits_the_cache/measure.sh
set -eu
cd "$(dirname "$0")"
root=$(cd ../../../.. && pwd)
work=/tmp/product_measure
rm -rf $work && mkdir -p $work
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
flags="--hints:off --warnings:off --path:$root/src -d:release"
exact="--passC:-ffp-contract=off"
fused="--passC:-ffp-contract=fast -d:fused"
build() { name=$1; shift; nim c $flags --nimcache:$work/cache_$name -o:$work/$name "$@" time.nim; }

# built four at a time, before anything is timed
build ours -d:way=ours & build byColumns $exact -d:way=byColumns & build byRows $exact -d:way=byRows & build plainBlocks $exact -d:way=plainBlocks & wait
build blocksOfTwo $exact -d:way=blocksOfTwo & build blocksOfFour $exact -d:way=blocksOfFour & build blocksOfEight $exact -d:way=blocksOfEight & build onlyKernel $exact -d:way=onlyKernel & wait
build blocksInPlace $exact -d:way=blocksInPlace & build fusedFour $fused -d:way=blocksOfFour & build fusedEight $fused -d:way=blocksOfEight & wait
# the kernel in plain Nim, by the shape of its tile
for tile in "2 4" "4 4" "4 6" "4 8" "6 8" "8 8"; do set -- $tile; build tile_$1_$2 $exact -d:way=plainBlocks -d:Tall=$1 -d:Wide=$2 & done; wait
laser() { name=$1; shift; (cd "$root" && sh tools/arraymancer.sh c --hints:off --warnings:off -d:danger -d:way=laser --nimcache:$work/cache_$name -o:$work/$name "$@" docs/devlog/data/a_product_that_fits_the_cache/time.nim); }
laser laserFour & laser laserEight -d:avx512 & wait
for way in ours plainBlocks byRows; do nim js $flags -d:nodejs -d:way=$way --nimcache:$work/cache_js_$way -o:$work/$way.js time.nim & done; wait

ways="byColumns byRows ours onlyKernel blocksInPlace plainBlocks blocksOfTwo blocksOfFour blocksOfEight fusedFour fusedEight laserFour laserEight"
for pass in 1 2; do
  for way in $ways; do
    sides="10 100 400 1000 1024 2000 1797x64x10"
    [ $way = byColumns ] && sides="10 100 400 1000 1024 1797x64x10"
    echo "$way $($work/$way $sides)"
  done
  echo "numpy $(uv run --quiet numpy_time.py 10 100 400 1000 1024 2000 1797x64x10)"
  echo "numpyFour $(OPENBLAS_CORETYPE=Haswell uv run --quiet numpy_time.py 10 100 400 1000 1024 2000 1797x64x10)"
  for tile in 2_4 4_4 4_6 4_8 6_8 8_8; do echo "tile_$tile $($work/tile_$tile 400)"; done
  for way in ours byRows plainBlocks; do echo "js_$way $(node $work/$way.js)"; done
done > $work/times.txt

# what each way fetches, counted by cachegrind with the first two caches of this machine
for way in byColumns byRows onlyKernel blocksInPlace blocksOfFour; do
  for side in 500 512; do
    (valgrind --tool=cachegrind --cache-sim=yes --cachegrind-out-file=/dev/null --I1=32768,8,64 --D1=49152,12,64 --LL=2097152,16,64 $work/$way count $side 2>&1 |
      awk -v way=$way -v side=$side '/D1  misses/ {gsub(",","",$4); a=$4} /LLd misses/ {gsub(",","",$4); b=$4} END {print way, side, a, b}' > $work/count_${way}_$side) &
  done; [ $way = byRows ] && wait
done; wait
cat $work/count_* > $work/counts.txt

python3 - $work <<'PY'
import json, platform, subprocess, sys
work = sys.argv[1]
times = {}
for line in open(work + "/times.txt"):
    way, numbers = line.split(" ", 1)
    for side, ns in json.loads(numbers).items():
        kept = times.setdefault(way, {})
        kept[side] = min(ns, kept.get(side, 1e30))
counts = {}
for line in open(work + "/counts.txt"):
    way, side, first, second = line.split()
    counts.setdefault(way, {})[side] = [int(first), int(second)]
run = lambda *c: subprocess.run(c, capture_output=True, text=True, stdin=subprocess.DEVNULL)
name = next(l.split(":")[1].strip() for l in open("/proc/cpuinfo") if l.startswith("model name"))
nim = run("nim", "--version").stdout.split("\n")[0].split()[3]
gcc = run("gcc", "-dumpfullversion").stdout.strip()
json.dump({
    "about": "Written by measure.sh. times: nanoseconds for each multiplication and its addition, the fastest run of two passes, by side of two square tables of float64 (1797x64x10 is 1797 by 64 times 64 by 10), one thread. counts: lines fetched into the first and into the second cache, by cachegrind, for one product (and for filling the tables, which is the same for every way).",
    "machine": f"a virtual machine, {name}, {platform.system()}",
    "tools": f"Nim {nim}, gcc {gcc}, Node {run('node', '--version').stdout.strip()}, {run('valgrind', '--version').stdout.strip()}",
    "times": times, "counts": counts}, open("measured.json", "w"), indent=1)
PY
rm -rf $work
