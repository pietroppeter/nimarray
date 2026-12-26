#!/bin/sh
# Looks for memory errors: runs the tests under lengi (https://github.com/MojzisekJan/lengi), an interpreter that checks every
# access to memory, and reports the memory that nobody gives back. The post: docs/devlog/a_memory_checker.nim.
#
#   sh tools/lengi.sh                         everything: Nim 2, Nimony, and the library as a C program uses it
#   sh tools/lengi.sh nim                     one of them: nim, nimony, library
#   sh tools/lengi.sh nim reuse views         only tests/test_reuse.nim and tests/test_views.nim
#   LENGI_FLAGS=--exclusive sh tools/lengi.sh nimony reuse     with more options of lengi's
#
# Each file is a program of its own, in a folder of its own (build/lengi/), several at a time (JOBS, one for each core).
# It runs before a release and after a change to code that handles memory, not in CI: it takes minutes (AGENTS.md).
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
# Somebody else's program, which runs here: read what changed before moving this commit.
commit=f9f19b7
nimonyHome="${NIMONY_HOME:-$HOME/.local/nimony}"
jobs="${JOBS:-$(nproc 2>/dev/null || sysctl -n hw.ncpu)}"
lengi="$here/deps/lengi"

[ -x "$nimonyHome/bin/nimony" ] || { echo "ERROR nimony not found: run sh tools/setup.sh, or set NIMONY_HOME"; exit 2; }
built="$commit $(git -C "$nimonyHome" rev-parse HEAD)"
if [ "$(cat "$lengi/built" 2>/dev/null || true)" != "$built" ]; then
  echo "building lengi $commit in deps/lengi (half a minute)"
  [ -d "$lengi/.git" ] || git clone -q https://github.com/MojzisekJan/lengi "$lengi"
  git -C "$lengi" cat-file -e "$commit" 2>/dev/null || git -C "$lengi" fetch -q origin
  git -C "$lengi" checkout -q "$commit"
  mkdir -p "$here/build"
  "$lengi/build.sh" "$nimonyHome" > "$here/build/lengi-build.log" 2>&1 || { tail -5 "$here/build/lengi-build.log"; exit 2; }
  echo "$built" > "$lengi/built"
fi

if [ "${1:-}" = --one ]; then   # one program, in its folder: how this script calls itself
  target=$2; file=$3
  name=$(basename "$file" .nim)
  folder="$here/build/lengi/$target-$name"
  mkdir -p "$folder"
  cd "$folder"
  began=$(date +%s)
  code=0
  case "$target" in
    nimony) "$lengi/bin/lengi" --nimony:"$nimonyHome/bin/nimony" --leaks --array-bounds ${LENGI_FLAGS:-} --path:"$here/src" "$file" ;;
    nim) "$lengi/bin/lengi" nim --leaks --array-bounds ${LENGI_FLAGS:-} --path:"$here/src" "$file" ;;
    library) "$lengi/bin/lengi" nim --leaks --array-bounds ${LENGI_FLAGS:-} --path:"$here/src" --threads:on \
      --nimMainPrefix:inside_narry_ "$file" ;;
  esac > out.txt 2> report.txt || code=$?
  took=$(($(date +%s) - began))
  if [ $code = 0 ]; then echo "ok $target $name $took s"
  elif [ $code = 103 ]; then echo "UNSUPPORTED $target $name $took s: $(grep -m1 'lengi:' report.txt || true)"
  else echo "ERROR $target $name $took s: $(grep -m1 'lengi:' report.txt || echo "exit code $code") (build/lengi/$target-$name/report.txt)"; fi
  exit 0
fi

targets="nim nimony library"
case "${1:-}" in nim|nimony|library) targets=$1; shift ;; esac
list=$(for target in $targets; do
  if [ "$target" = library ]; then echo "library $here/tests/library/checked.nim"
  elif [ $# -gt 0 ]; then for name in "$@"; do echo "$target $here/tests/test_$name.nim"; done
  else for file in "$here"/tests/test_*.nim; do echo "$target $file"; done; fi
done)
log="$here/build/lengi/summary.txt"
mkdir -p "$here/build/lengi"
echo "$list" | xargs -P "$jobs" -L 1 sh "$here/tools/lengi.sh" --one | tee "$log"
bad=$(grep -c '^ERROR' "$log" || true)
echo "$(grep -c '^ok' "$log" || true) programs without an error, $bad with one, $(grep -c '^UNSUPPORTED' "$log" || true) that lengi cannot run"
[ "$bad" = 0 ]
