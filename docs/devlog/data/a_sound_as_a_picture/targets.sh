#!/bin/sh
# Runs check.nim on the three targets and writes what each printed to targets.txt, then runs
# tape.nim once on C and writes tape.txt.
#   sh docs/devlog/data/a_sound_as_a_picture/targets.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
root=$(cd ../../../.. && pwd)
work=/tmp/sound_targets
# Nimony writes its nimcache beside the source: compile copies, outside the repository, with
# the folders of the two posts whose files tune.nim uses.
rm -rf $work && mkdir -p $work/a_sound_as_a_picture
cp ./*.nim $work/a_sound_as_a_picture/
cp -r ../why_many_dimensions ../pictures_of_an_array $work/
nimName="Nim $(nim --version | head -1 | cut -d' ' -f4)"
flags="--hints:off --warnings:off --path:$root/src"
echo "$nimName, C | $(nim r $flags check.nim 2>&1 | tail -1)" > $work/1 &
echo "$nimName, JavaScript on Node | $(nim js $flags -d:nodejs -o:$work/check.js -r check.nim 2>&1 | tail -1)" > $work/2 &
echo "Nimony $(grep '^NIMONY=' "$root/reference/PIN" | cut -c8-14) | $(cd $work/a_sound_as_a_picture && nimony c -r --path:"$root/src" check.nim 2>&1 | tail -1)" > $work/3 &
wait
cat $work/1 $work/2 $work/3 > targets.txt
# a cap on memory, since a longer signal might not fit
(ulimit -v 6000000; nim r -d:release $flags tape.nim > tape.txt)
rm -rf $work
cat targets.txt tape.txt
