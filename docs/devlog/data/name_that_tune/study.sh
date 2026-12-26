#!/bin/sh
# Runs study.nim in five parts at once and puts them together in study.json.
#   sh docs/devlog/data/name_that_tune/study.sh
set -eu
cd "$(dirname "$0")"
work=/tmp/tune_study
rm -rf $work && mkdir -p $work
nim c -d:release --hints:off --warnings:off --path:../../../../src -o:$work/study study.nim
for i in 1 2 3 4 5; do $work/study $i $work/$i.json & done
wait
python3 - $work <<'P'
import json, sys
res = {}
for i in range(1, 6): res.update(json.load(open(f"{sys.argv[1]}/{i}.json")))
open("study.json", "w").write(json.dumps(res, indent=1) + "\n")
P
rm -rf $work
