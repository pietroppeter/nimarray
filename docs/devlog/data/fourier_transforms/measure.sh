#!/bin/sh
# Takes the timings of the post Fourier transforms, one program after the other on a quiet machine (two minutes), and
# writes speed.json: nanoseconds for each number of the signals. From the root of the repository; needs clang, Nimony, Node and uv.
set -eu
here=docs/devlog/data/fourier_transforms
build=build/fourier
mkdir -p $build
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
flags="-d:release --hints:off --warnings:off"
nim c $flags --cc:gcc --nimcache:$build/gcc_c -o:$build/gcc $here/speed.nim
nim c $flags --cc:clang --nimcache:$build/clang_c -o:$build/clang $here/speed.nim
nim js $flags -d:nodejs -o:$build/speed.js $here/speed.nim
nimony c -d:release --path:src -o:$build/nimony $here/speed.nim
nim c $flags --cc:gcc --nimcache:$build/pieces_c -o:$build/pieces $here/pieces.nim
# three times around, because a shared machine is slower for some seconds: the fastest of the three is kept
for name in numpy gcc clang nimony js pieces; do : > $build/$name.txt; done
for pass in 1 2 3; do
  uv run -q --no-project --with numpy==2.5.5 python $here/speed.py >> $build/numpy.txt
  $build/gcc >> $build/gcc.txt
  $build/clang >> $build/clang.txt
  $build/nimony >> $build/nimony.txt
  node $build/speed.js >> $build/js.txt
  $build/pieces >> $build/pieces.txt
done
python3 - $build $here/speed.json <<'P'
import json, sys
build, out = sys.argv[1:]
times = {}
for name in ["numpy", "gcc", "clang", "nimony", "js", "pieces"]:
    best = times[name] = {}
    for line in open(f"{build}/{name}.txt"):
        what, ns = line.split()
        best[what] = min(best.get(what, 1e300), round(float(ns), 2))
json.dump({"about": "Nanoseconds a number, the fastest round of three passes: written by measure.sh", "times": times}, open(out, "w"), indent=1)
P
