#!/bin/sh
# Times the library before and after this step with two C compilers, gcc and clang, on one machine: bench.nim of
# tools/bench on the src/ of the commit before (798b883) and on the src/ of this checkout, taking turns, the faster
# of three rounds. It prints a line for each case that moved by more than a tenth: group, case, items, compiler,
# nanoseconds an item before and after. About three minutes, on a quiet machine.
#   sh docs/devlog/data/the_slow_loops/two_builds.sh
set -eu
root="$(cd "$(dirname "$0")/../../../.." && pwd)"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/before" "$work/after"
git -C "$root" archive 798b883 src tools | tar x -C "$work/before"
cp -r "$root/src" "$root/tools" "$work/after/"
for which in before after; do
  for cc in gcc clang; do
    # nim.cfg of the repository would put its own src/ on the path
    (cd "$work/$which" && nim c --cc:$cc --hints:off --warnings:off -d:release --skipParentCfg:on --path:src \
      --nimcache:$cc.cache -o:$cc tools/bench/bench.nim) &
  done
done
wait
python3 - "$work" <<'END'
import subprocess, sys
work, best = sys.argv[1], {}
for again in range(3):
    for group in ("elementwise", "comparisons", "reductions", "making", "dtypes", "picking"):
        for size in ("1000", "1000000"):
            for cc in ("gcc", "clang"):
                for which in ("before", "after"):
                    ran = subprocess.run([f"{work}/{which}/{cc}", size, group, "2"], capture_output=True, text=True, check=True)
                    for line in ran.stdout.splitlines():
                        _, case, _, each, _ = line.split(" | ")
                        pair = best.setdefault((group, case, size, cc), {})
                        pair[which] = min(pair.get(which, 1e30), float(each))
for key, pair in best.items():
    if abs(pair["after"] / pair["before"] - 1) > 0.1:
        print(" | ".join(key), "|", round(pair["before"], 3), "|", round(pair["after"], 3))
END
