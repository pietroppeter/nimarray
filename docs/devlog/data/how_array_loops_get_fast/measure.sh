#!/bin/sh
# Takes every timing of the post *How array loops get fast* and writes measured.json, and
# writes what reuse_check.nim prints to reuse_check.txt and reuse_check_nimony.txt. The programs: one_loop.nim (one
# operation, by hand) on C with -d:release and -d:danger, by Nimony and in a headless
# Chromium; chains.nim (2, 4 and 12 operations) on C and in Chromium; browser_rows.js with
# kernels.c in WebAssembly; library.nim on nimarray at the commit below and on the same with
# prototype.diff; numpy_ops.py on NumPy, with all its vector instructions and with its
# baseline. About two minutes. Run by hand on a quiet machine, with clang and lld installed:
# the page reads the file and times nothing.
#   sh docs/devlog/data/how_array_loops_get_fast/measure.sh
set -eu
cd "$(dirname "$0")"
here=$(pwd)
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
commit=57072f6
flags="--hints:off --warnings:off"
work=/tmp/fast_loops
rm -rf $work && mkdir -p $work/code $work/now $work/changed
git -C ../../../.. archive $commit src | tar x -C $work/now
git -C ../../../.. archive $commit src | tar x -C $work/changed
(cd $work/changed/src && patch -s -p1 < "$here/prototype.diff")
# compiled outside the repository: its config.nims would put its own src/ on the path, and
# Nimony writes beside the source
cp ./*.nim ./*.c ./*.js ./*.py $work/code/ && cd $work/code
nim c $flags -d:release --nimcache:$work/c1 -o:loop_release one_loop.nim &
nim c $flags -d:danger --nimcache:$work/c2 -o:loop_danger one_loop.nim &
nim c $flags -d:danger --nimcache:$work/c3 -o:chains_c chains.nim &
nim js $flags -d:danger -o:loop.js one_loop.nim &
wait
for kind in release danger; do
  for which in now changed; do
    nim c $flags -d:$kind --path:$work/$which/src --nimcache:$work/$which.$kind -o:library_${which}_$kind library.nim &
  done
done
wait
nim js $flags -d:danger -o:chains.js chains.nim
nimony c -d:danger -o:loop_nimony one_loop.nim >/dev/null 2>&1
nim c $flags -d:danger -o:reuse_c reuse_check.nim
nimony c -o:reuse_nimony reuse_check.nim >/dev/null 2>&1
for simd in "" -msimd128; do
  clang --target=wasm32 -O3 $simd -nostdlib -Wl,--no-entry -Wl,--export=add -Wl,--export=addBytes -o kernels$simd.wasm kernels.c
done
sed -i "s|'WASM_SIMD'|'$(base64 -w0 kernels-msimd128.wasm)'|; s|'WASM'|'$(base64 -w0 kernels.wasm)'|" browser_rows.js
./reuse_c > "$here/reuse_check.txt"
./reuse_nimony > "$here/reuse_check_nimony.txt"   # the same but for one line: `x = x + a`
browser() { NODE_PATH=$(npm root -g) node "$here/../what_does_a_plus_b_times_c_cost/browser.cjs" "$1" | sed -n '2p'; }
{
  echo '{'
  echo '  "about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds per item, the fastest of nine rounds of at least 10 ms each. Times move from machine to machine: read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')\","
  echo "  \"tools\": \"Nim $(nim --version | head -1 | cut -d' ' -f4) with $(gcc --version | head -1 | sed 's/ (.*)//'), Nimony $(grep '^NIMONY=' "$here/../../../../reference/PIN" | cut -c8-14), $(clang --version | head -1 | sed 's/.*clang/clang/; s/ (.*//') for WebAssembly, $(NODE_PATH=$(npm root -g) node "$here/../what_does_a_plus_b_times_c_cost/browser.cjs" | head -1 | sed 's/.*"\(Chromium [^"]*\)".*/\1/')\","
  echo "  \"commit\": \"$commit\","
  echo "  \"loop_release\": $(./loop_release),"
  echo "  \"loop_danger\": $(./loop_danger),"
  echo "  \"loop_nimony\": $(./loop_nimony),"
  echo "  \"loop_browser\": $(browser loop.js),"
  echo "  \"chains_c\": $(./chains_c),"
  echo "  \"chains_browser\": $(browser chains.js),"
  echo "  \"rows_browser\": $(browser browser_rows.js),"
  for kind in release danger; do
    for which in now changed; do echo "  \"library_${which}_$kind\": $(./library_${which}_$kind),"; done
  done
  echo "  \"numpy\": $(uv run --quiet numpy_ops.py),"
  echo "  \"numpy_baseline\": $(NPY_DISABLE_CPU_FEATURES='X86_V4 AVX512_ICL AVX512_SPR X86_V3' uv run --quiet numpy_ops.py)"
  echo '}'
} > "$here/measured.json"
python3 -c "import json, sys; json.load(open(sys.argv[1]))" "$here/measured.json"
rm -rf $work
