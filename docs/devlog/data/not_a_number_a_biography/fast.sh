#!/bin/sh
# Builds and runs fast.c with two compilers, with and without -ffast-math: sh fast.sh > fast.txt
cd "$(dirname "$0")"
for cc in gcc clang; do for flags in "-O2" "-O2 -ffast-math"; do
  $cc $flags fast.c -o /tmp/fast -lm 2>/dev/null && echo "$cc $($cc -dumpversion) $flags | $(/tmp/fast 0)"
done; done
