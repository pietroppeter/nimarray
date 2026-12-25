#!/bin/sh
# Builds nimarray's library (tools/library.nim) and uses it three ways: a C program that includes nimarray.h, and the
# whole suite of tests on Nim and on Nimony, linked to the library in place of compiling the CPU backend.
#
#   sh tools/librarytest.sh                  all three
#   sh tools/librarytest.sh c nim            some of them: c, nim, nimony
#
# The library is the quick build (--debug), with every check of Nim's in it.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
cd "$here"
out="$here/build/debug"
library="$out/libnimarray.a"
nim r --hints:off tools/library.nim --debug --out:"$out"
for client in ${*:-c nim nimony}; do
  case "$client" in
    c)
      ${CC:-cc} -std=gnu11 -Wall -Wextra -Werror -g -I "$out" tests/library/client.c "$library" -o "$out/client" -lm -lpthread
      "$out/client"
      # with valgrind, where there is one: no piece of memory lost, none read after it was given back
      if command -v valgrind >/dev/null 2>&1; then valgrind -q --leak-check=full --error-exitcode=9 "$out/client"; fi ;;
    nim) nim r --nimcache:"$out/nim" -d:nimarrayLibrary="$library" tests/all.nim ;;
    nimony) NIMONY_FLAGS="-d:nimarrayLibrary=$library" sh tools/nimonytest.sh ;;
    *) echo "ERROR no client $client: c, nim or nimony"; exit 2 ;;
  esac
done
