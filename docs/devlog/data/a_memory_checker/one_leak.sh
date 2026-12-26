#!/bin/sh
# One leak, every tool: sh one_leak.sh <a checkout of narry from before the fix, e93ccda^> <lengi>
# Prints, for each tool, what it says about leak.nim (the last lines) and how long the run took, compilation left out.
set -u
src=$1/src; lengi=$2
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d); cp "$here/leak.nim" "$work"; cd "$work"   # away from this repository, whose nim.cfg names its own src
nim="nim c --hints:off --warnings:off --path:$src"
$nim --nimcache:c1 -d:showKept -d:nimAllocStats -o:counted leak.nim
$nim --nimcache:c2 -d:useMalloc --debugger:native -o:malloc leak.nim
$nim --nimcache:c3 -d:useMalloc --debugger:native --passC:-fsanitize=address --passL:-fsanitize=address -o:asan leak.nim
say() { echo "== $1"; shift; began=$(date +%s%N); "$@" > out.txt 2>&1; echo "exit $?, $(( ($(date +%s%N) - began) / 1000000 )) ms"; cut -c1-170 out.txt | grep -v '^$' | head -${LINES_OF:-14}; }
say "Nim's own count" ./counted
say "alone" ./malloc
say "valgrind" valgrind --leak-check=full --error-exitcode=9 ./malloc
say "AddressSanitizer" ./asan
say "lengi (with the compilation)" "$lengi" nim --leaks --path:"$src" leak.nim
rm -rf "$work"
