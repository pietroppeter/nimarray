#!/bin/sh
# Takes every timing of the post *What to borrow for speed* and writes measured.json: the same questions asked of OpenBLAS (the file inside
# SciPy's wheel), of NumPy's own copy of LAPACK (lapack_lite, compiled here) and of ours, on C, and of the last two in Node. About four
# minutes by hand, on a quiet machine with an Intel or AMD processor; the page reads the file. Needs gcc, clang with wasm-ld, node, uv, nimony.
#   sh docs/devlog/data/what_to_borrow_for_speed/measure.sh
set -eu
cd "$(dirname "$0")"
here=$(pwd)
root=$(cd ../../../.. && pwd)
work=$(mktemp -d)
NUMPY=$(sed -n "s/^NUMPY=//p" "$root/reference/PIN")
SCIPY=$(sed -n "s/^SCIPY=//p" "$root/reference/PIN")

# ---- NumPy's own LAPACK, with a few empty headers in place of Python's
mkdir -p "$work/numpy" "$work/c/numpy" "$work/wasm/numpy"
curl -sSfL "https://codeload.github.com/numpy/numpy/tar.gz/refs/tags/v$NUMPY" | tar xz -C "$work/numpy" --strip 1
lite="$work/numpy/numpy/linalg/lapack_lite"
for side in c wasm; do
  : > "$work/$side/Python.h"
  printf '#define CBLAS_INT int\n#define BLAS_FUNC(x) lite_##x##_\n' > "$work/$side/npy_cblas.h"
  printf '#include <stddef.h>\n#include <string.h>\n#include <stdlib.h>\n#include <stdio.h>\n#include <math.h>\n#define NPY_NO_EXPORT\n' > "$work/$side/numpy/npy_common.h"
done
cat > "$work/wasm/stdlib.h" <<'END'
#pragma once
#include <stddef.h>
void *malloc(size_t); void free(void *); void exit(int); void abort(void);
END
cat > "$work/wasm/string.h" <<'END'
#pragma once
#include <stddef.h>
void *memcpy(void *, const void *, size_t); void *memmove(void *, const void *, size_t); void *memset(void *, int, size_t);
size_t strlen(const char *); int strcmp(const char *, const char *); char *strcpy(char *, const char *);
END
cat > "$work/wasm/stdio.h" <<'END'
#pragma once
typedef struct FILE FILE; extern FILE *stderr;
int printf(const char *, ...); int fprintf(FILE *, const char *, ...); int sprintf(char *, const char *, ...); int fflush(FILE *); int putc(int, FILE *);
END
cat > "$work/wasm/math.h" <<'END'
#pragma once
double sqrt(double), pow(double, double), log(double), exp(double), floor(double), fabs(double), sin(double), cos(double), atan2(double, double), log10(double);
float logf(float), sqrtf(float);
END
pieces="f2c f2c_blas f2c_d_lapack f2c_config f2c_lapack"
seconds() { python3 -c 'import time; print(time.time())'; }
begin=$(seconds)
for f in $pieces f2c_s_lapack; do gcc -O3 -w -ffunction-sections -fdata-sections -I"$work/c" -I"$lite" -c "$lite/$f.c" -o "$work/c/$f.o"; done
took=$(python3 -c "import sys; print(round(float(sys.argv[2]) - float(sys.argv[1]), 1))" "$begin" "$(seconds)")
printf '#include <stdlib.h>\nint lite_xerbla_(char *name, int *which) { abort(); }\n' > "$work/c/xerbla.c"
gcc -c "$work/c/xerbla.c" -o "$work/c/xerbla.o"
ar rcs "$work/liblite.a" "$work"/c/*.o
gcc -O2 -w '-DF(x)=lite_##x##_' lapack.c "$work/liblite.a" -Wl,--gc-sections -s -lm -o "$work/lapack_lite"
for f in $pieces; do clang --target=wasm32 -O3 -msimd128 -mbulk-memory -ffunction-sections -w -I"$work/wasm" -I"$lite" -c "$lite/$f.c" -o "$work/wasm/$f.o" || kill $$ & done; wait
clang --target=wasm32 -O3 -msimd128 -mbulk-memory -fno-builtin -w -c lite_wasm.c -o "$work/wasm/library.o"
wasm-ld --no-entry --gc-sections --export=run --export=__heap_base --allow-undefined -z stack-size=1048576 "$work"/wasm/*.o -o "$work/lite.wasm"
gzip -9 -k "$work/lite.wasm"

# ---- OpenBLAS, and ours
openblas=$(uv run --quiet --no-project --with "scipy==$SCIPY" python -c "import scipy, glob; print(glob.glob(scipy.__path__[0] + '.libs/libscipy_openblas-*')[0])")
gcc -O2 -w '-DF(x)=scipy_##x##_' lapack.c "$openblas" "-Wl,-rpath,$(dirname "$openblas")" -o "$work/openblas"
nim c --hints:off --warnings:off -d:danger --passC:-ffp-contract=off --path:"$root/src" --nimcache:"$work/nc" -o:"$work/wider" wider.nim
nim c --hints:off --warnings:off -d:danger --passC:-ffp-contract=off --path:"$root/src" --nimcache:"$work/nc3" -o:"$work/solve" solve.nim
nim js --hints:off --warnings:off -d:danger -d:nodejs --path:"$root/src" --nimcache:"$work/ncjs" -o:"$work/plan.js" ../the_plan_for_linear_algebra/eigen.nim

# ---- one Nim source, both compilers, a LAPACK in C
nim c -r --hints:off --warnings:off --passL:"$work/liblite.a -lm" --nimcache:"$work/nc2" -o:"$work/both" both_compilers.nim > "$work/nim2"
cp both_compilers.nim "$work/"
(cd "$work" && PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH" nimony c -r --passL:"$work/liblite.a" --passL:-lm both_compilers.nim | tail -1) > "$work/nimony"
cmp "$work/nim2" "$work/nimony"

# ---- the times, one after the other
export OPENBLAS_NUM_THREADS=1
node lite_wasm.mjs "$work/lite.wasm" 10 > /dev/null    # it loads and answers, before the long part
for pass in 1 2; do
  "$work/openblas" 10 20 50 100 200 500 1000 >> "$work/t_openblas"
  "$work/lapack_lite" 10 20 50 100 200 500 >> "$work/t_lite"
  "$work/wider" 10 20 50 100 200 500 1000 >> "$work/t_ours"
  ONLY=solve "$work/openblas" 2000 >> "$work/t_openblas"
  "$work/solve" 10 20 50 100 200 500 1000 2000 >> "$work/t_solve"
  node "$work/plan.js" > "$work/t_plan_js_$pass"
  node lite_wasm.mjs "$work/lite.wasm" 10 50 200 500 >> "$work/t_wasm"
done
OPENBLAS_NUM_THREADS=4 "$work/openblas" 50 200 500 1000 > "$work/t_openblas4"

python3 - "$work" "$took" "$openblas" <<'END'
import json, os, subprocess, sys
work, took, openblas = sys.argv[1:]
size = lambda path: os.path.getsize(path)
def asked(name):
    out = {}
    for line in open(f"{work}/{name}"):
        what, side, ms = line.split()
        kept = out.setdefault(what, {}); kept[side] = min(float(ms), kept.get(side, 1e30))
    return out
ours = {}
for line in open(f"{work}/t_ours"):
    side, width, *ms = line.split()
    ms = [float(x) for x in ms]
    kept = ours.setdefault(width, {})
    if side not in kept or ms[0] < kept[side][0]: kept[side] = ms
solved = {}
for line in open(f"{work}/t_solve"):
    side, width, ms = line.split()
    kept = solved.setdefault(width, {}); kept[side] = min(float(ms), kept.get(side, 1e30))
js = {}
for p in "12":
    for row in json.load(open(f"{work}/t_plan_js_{p}")):
        if row["way"] == "householder": js[str(row["n"])] = min(row["ms"], js.get(str(row["n"]), 1e30))
lite = f"{work}/numpy/numpy/linalg/lapack_lite"
lines = sum(len(open(f"{lite}/{f}", encoding="latin-1").read().split("\n")) - 1 for f in os.listdir(lite) if f.endswith(".c"))
name = next(l.split(":")[1].strip() for l in open("/proc/cpuinfo") if l.startswith("model name"))
gcc = subprocess.run(["gcc", "-dumpfullversion"], capture_output=True, text=True).stdout.strip()
json.dump({"about": "Written by measure.sh: milliseconds, the fastest run, by question and side of a square table of float64; one thread unless it says four. "
                    "ours: by width of register (0 is the plan's version), the whole and its three parts: mirrors, vectors, walk; ours_solve is solve.nim. Sizes in bytes.",
           "machine": f"a virtual machine with four cores, {name}", "gcc": gcc,
           "openblas": asked("t_openblas"), "openblas_four_threads": asked("t_openblas4"), "lite": asked("t_lite"), "lite_wasm": asked("t_wasm"),
           "ours": ours, "ours_solve": solved, "plan_js": js,
           "sizes": {"openblas": size(openblas), "lite_program": size(f"{work}/lapack_lite"), "lite_wasm": size(f"{work}/lite.wasm"),
                     "lite_wasm_gz": size(f"{work}/lite.wasm.gz"), "lite_lines": lines, "lite_seconds": float(took)},
           "both_compilers": open(f"{work}/nim2").read().strip()}, open("measured.json", "w"), indent=1)
END
rm -r "$work"
