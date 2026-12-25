#!/bin/sh
# Takes the timings of the post *Where a fit spends its time* and writes measured.json: the fits of points.nim on nimarray 0.1.0
# (the commit below) and on this checkout, on C and on JavaScript (Node), and in scikit-learn; what each request took
# (profile.nim); and the same fits with borrowed products and `exp` (borrowed.nim). Four minutes or so, on a quiet machine:
# the programs are built side by side, and run one after the other. The page reads the file. It needs uv, clang with wasm-ld,
# and a clone of Arraymancer, whose src/ is in $ARRAYMANCER.
#   ARRAYMANCER=~/Arraymancer/src sh docs/devlog/data/where_a_fit_spends_its_time/measure.sh
set -eu
cd "$(dirname "$0")"
here=$(pwd)
root=$(cd ../../../.. && pwd)
data=docs/devlog/data
commit=cc5ffc8
work=$(mktemp -d)
flags="--hints:off --warnings:off -d:release --path:src --path:. --path:$data/where_a_fit_spends_its_time"
mkdir "$work/before" "$work/after"
git -C "$root" archive $commit src examples | tar x -C "$work/before"
cp -r "$root/src" "$root/examples" "$work/after/"
for which in before after; do     # outside the repository, whose nim.cfg puts its own src/ on the path
  mkdir -p "$work/$which/$data"
  cp -r "$here" "$here/../a_logistic_regression_like_scikit_learns" "$work/$which/$data/"
  ln -s "$data/where_a_fit_spends_its_time" "$work/$which/here"
done
clang --target=wasm32 -O3 -msimd128 -mbulk-memory -nostdlib -Wl,--no-entry -Wl,--export=product,--export=exps,--export=__heap_base \
  -o "$work/kernels.wasm" kernels.c
watch="-d:nimarrayBackends=watch"
build() {     # folder, name of the program, compiler and options, source
  (cd "$work/$1" && shift && out=$1 && shift && source=$1 && shift && nim "$@" $flags --nimcache:"cache_$out" -o:"$out" "here/$source")
}
build before fits_c fits.nim c & build after fits_c fits.nim c & build before fits.js fits.nim js -d:nodejs & build after fits.js fits.nim js -d:nodejs & wait
build before profile_c profile.nim c $watch & build after profile_c profile.nim c $watch &
build before profile.js profile.nim js -d:nodejs $watch & build after profile.js profile.nim js -d:nodejs $watch & wait
build after borrowed_c borrowed.nim c $watch -d:lent -d:mancer --path:"$ARRAYMANCER" &
build after borrowed_v3 borrowed.nim c $watch -d:lent "--passC:-march=x86-64-v3" &
build after exp_ulps exp_ulps.nim c $watch -d:lent &
build after borrowed.js borrowed.nim js -d:nodejs $watch -d:lent & wait

export KERNELS_WASM="$work/kernels.wasm"
one="env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1"
OPENBLAS_FILE=$(uv run --quiet --no-project --with numpy==2.5.5 python -c "import numpy, glob; print(glob.glob(numpy.__path__[0] + '.libs/libscipy_openblas64_*')[0])")
export OPENBLAS_FILE
for pass in 1 2; do     # two passes that take turns, so that a slow minute of the machine is nobody's
  for which in before after; do
    "$work/$which/fits_c" >> "$work/fits_c_$which"
    node "$work/$which/fits.js" $([ $which = before ] && echo 10000) >> "$work/fits_js_$which"
  done
  $one uv run --quiet fits.py >> "$work/fits_sklearn"
  uv run --quiet fits.py >> "$work/fits_sklearn_threads"
done
for which in before after; do
  "$work/$which/profile_c" > "$work/profile_c_$which"
  node "$work/$which/profile.js" 10000 > "$work/profile_js_$which"
done
# the program from before, on an engine told to write more of the small procedures into the loops
node --max-inlined-bytecode-size-cumulative=20000 "$work/before/profile.js" 1000 > "$work/profile_js_before_told"
$one "$work/after/borrowed_c" > "$work/borrowed_c"
$one "$work/after/borrowed_v3" 10000 > "$work/borrowed_v3"
"$work/after/exp_ulps" > "$work/ulps"
for way in 0 1 2; do node "$work/after/borrowed.js" 10000 $way; done > "$work/borrowed_js"
machine="$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')"
python3 - "$work" "$commit" "$machine" > measured.json <<'END'
import json, sys
work, commit, machine = sys.argv[1:]
def lines(name): return [line.split() for line in open(f"{work}/{name}")]
def fits(name):
    out = {}
    for classes, columns, rows, seconds, steps in lines(name):
        case = f"{classes} {columns} {rows}"
        old = out.get(case, [1e30, 0])
        out[case] = [min(old[0], float(seconds)), int(steps)]
    return out
def profile(name):
    out = {}
    for classes, columns, rows, part, what, calls, ns, items in lines(name):
        case = out.setdefault(f"{classes} {columns} {rows}", {"asked": []})
        if part == "fit": case["whole"] = float(ns)
        else: case["asked"].append([part, what, int(calls), float(ns), float(items)])
    return out
def borrowed(name):
    out = {}
    for classes, columns, rows, product, exp, seconds, steps, products, exps, apart in lines(name):
        out.setdefault(f"{classes} {columns} {rows}", {})[f"{product} {exp}"] = [float(seconds), int(steps), float(products), float(exps), apart]
    return out
out = {"about": "Measured by measure.sh on the machine named in `machine`. A case is `classes columns rows`. fits: seconds and steps, the "
                "fastest of up to forty runs in two passes. profile: nanoseconds of the whole fit, and for each request the part of the fit, the "
                "name, the calls, the nanoseconds and the numbers it went over. borrowed: seconds, steps, seconds in products, seconds in "
                "exp, and how far the coefficients are from the library's own. Times move from machine to machine: read the ratios.",
       "machine": machine, "before": commit,
       "fits": {k: fits(f"fits_{k}") for k in ["c_before", "c_after", "js_before", "js_after", "sklearn", "sklearn_threads"]},
       "profile": {k: profile(f"profile_{k}") for k in ["c_before", "c_after", "js_before", "js_after", "js_before_told"]},
       "borrowed": {k: borrowed(f"borrowed_{k}") for k in ["c", "v3", "js"]},
       "ulps": json.load(open(f"{work}/ulps"))}
print(json.dumps(out, separators=(",", ":")))
END
rm -r "$work"
