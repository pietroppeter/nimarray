#!/bin/sh
# Times speed.nim on C and in JavaScript, one after the other, and writes speed.json with the machine it ran on.
set -eu
cd "$(dirname "$0")"
src=$(cd ../../../../src && pwd)
nim c -d:release --hints:off --warnings:off --path:$src -o:/tmp/town_speed speed.nim
nim js -d:release -d:nodejs --hints:off --warnings:off --path:$src -o:/tmp/town_speed.js speed.nim
c=$(/tmp/town_speed); js=$(node /tmp/town_speed.js)
cpu=$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ *//')
printf '{"about": "Milliseconds, the best of several rounds; written by measure.sh.",\n "machine": "a cloud machine, %s", "node": "%s",\n "c": %s,\n "js": %s}\n' "$cpu" "$(node --version)" "$c" "$js" > speed.json
cat speed.json
