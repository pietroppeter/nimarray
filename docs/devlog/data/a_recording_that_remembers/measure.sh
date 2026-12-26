#!/bin/sh
# Times the tape and the CPU backend (speed.nim), on C and on JavaScript, and the narry of before this step
# on what it could do. Writes c.txt, js.txt and before.txt beside this file. About two minutes; run it from the root.
set -e
here=docs/devlog/data/a_recording_that_remembers
out=$(mktemp -d)
nim c -d:danger --hints:off -o:$out/now $here/speed.nim
nim js -d:nodejs -d:danger --hints:off -o:$out/now.js $here/speed.nim
# the commit before the step, in a folder of its own, outside the repository
mkdir $out/before
git archive 5d80d780 | tar -x -C $out/before
mkdir -p $out/before/$here
cp $here/speed.nim $out/before/$here/
(cd $out/before && nim c -d:danger -d:before --hints:off -o:$out/then $here/speed.nim)
$out/now > $here/c.txt
node $out/now.js > $here/js.txt
$out/then > $here/before.txt
