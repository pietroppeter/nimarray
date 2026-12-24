#!/bin/sh
# Counts the lines each walk of misses.nim fetches, with Valgrind's cachegrind simulating
# the first two cache levels of the machine that took the timings (48 KB in 64 sets of 12
# lines; 2 MB in 2048 sets of 16), and writes misses.json. Cachegrind runs the real program
# and simulates the caches: it counts, it does not time. Run by hand; the page reads the file.
#   sh docs/devlog/data/are_smaller_strides_faster/misses.sh
set -eu
cd "$(dirname "$0")"
nim c --hints:off --warnings:off -d:danger -o:/tmp/misses misses.nim

count() {
  # prints: offset, read misses of the first level, read misses of the second
  valgrind --tool=cachegrind --cache-sim=yes --D1=49152,12,64 --LL=2097152,16,64 \
    --cachegrind-out-file=/dev/null /tmp/misses "$@" 2>&1 | awk '
      /^[0-9]+ [0-9.e+]+$/ { offset = $1 }
      /D1  misses:/ { gsub(/[(,]/, ""); d1 = $5 }
      /LLd misses:/ { gsub(/[(,]/, ""); ll = $5 }
      END { print offset, d1, ll }'
}

{
  echo '{'
  echo '  "about": "Lines fetched by each walk of misses.nim, counted by Valgrind cachegrind (misses.sh) simulating a first level of 48 KB (64 sets of 12 lines) and a second of 2 MB (2048 sets of 16), lines of 64 bytes. A simulation: counts, not times. `l1` and `l2` are the reads that had to fetch into each level, with what filling the block costs taken away; for a stride, the reads of the second pass.",'
  echo "  \"tool\": \"$(valgrind --version), $(date -u +'%d %B %Y')\","
  echo '  "square": ['
  sep=''
  for n in 125 1000 1024; do
    set -- $(count none $n); b1=$2; b2=$3
    for walk in rows columns; do
      set -- $(count $walk $n)
      printf '%s    {"walk": "%s", "n": %d, "offset": %d, "reads": %d, "l1": %d, "l2": %d}' \
        "$sep" $walk $n $1 $((n * n)) $(($2 - b1)) $(($3 - b2))
      sep=',
'
    done
  done
  echo
  echo '  ],'
  echo '  "stride": ['
  sep=''
  for s in 1 8 16 32 33 64 67; do
    set -- $(count stride $s 1); b1=$2; b2=$3
    set -- $(count stride $s 2)
    printf '%s    {"stride": %d, "offset": %d, "reads": 20000, "l1": %d, "l2": %d}' \
      "$sep" $s $1 $(($2 - b1)) $(($3 - b2))
    sep=',
'
  done
  echo
  echo '  ]'
  echo '}'
} > misses.json
cat misses.json
