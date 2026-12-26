#!/bin/sh
# How long narry's whole suite takes on Nim 2 as it is, with AddressSanitizer and under valgrind: sh suite.sh <repository>
# The compilations and the runs are timed apart, in seconds. lengi's times are in what tools/lengi.sh prints.
set -u
cd "$1"
work=$(mktemp -d)
timed() { name=$1; shift; began=$(date +%s); "$@" > "$work/out.txt" 2>&1; code=$?; echo "$name $(($(date +%s) - began)) s, exit $code"; [ $code = 0 ] || tail -5 "$work/out.txt" | cut -c1-200; }
nim="nim c --hints:off --warnings:off"
timed "compile as it is" $nim --nimcache:$work/c1 -o:$work/plain tests/all.nim
timed "run as it is" $work/plain
timed "compile with AddressSanitizer" $nim --nimcache:$work/c2 -d:useMalloc --debugger:native --passC:-fsanitize=address --passL:-fsanitize=address -o:$work/asan tests/all.nim
timed "run with AddressSanitizer" $work/asan
timed "compile for valgrind" $nim --nimcache:$work/c3 -d:useMalloc --debugger:native -o:$work/malloc tests/all.nim
# exit 124: stopped after 20 minutes
timed "run under valgrind" timeout 1200 valgrind -q --leak-check=full --error-exitcode=9 $work/malloc
rm -rf "$work"
