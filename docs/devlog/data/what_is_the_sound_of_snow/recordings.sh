#!/bin/sh
# Fetches the six recordings of steps in snow from Freesound (its previews, MP3), turns them into 16,000 samples a second for study.nim,
# and cuts the two clips the page plays.
#   sh docs/devlog/data/what_is_the_sound_of_snow/recordings.sh FOLDER      (needs curl and ffmpeg)
set -eu
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1" && cd "$1"
get() {
  [ -f $1.mp3 ] || curl -sSfL -o $1.mp3 "https://cdn.freesound.org/previews/$(($1 / 1000))/$1_$2-hq.mp3"
  ffmpeg -v error -y -t 60 -i $1.mp3 -ac 1 -ar 16000 -f f32le $1.f32
}
get 614052 1687243     # Snstro, footsteps on snow at -20 degrees C
get 614051 1687243     # Snstro, footsteps on snow at 0 degrees C
get 376186 3204902      # GordoH, a very cold day in Oregon
get 161192 2900702     # vivanomadia, Ouje-Bougoumou, Quebec
get 454021 612689      # kyles, boots, squeaky snow
get 260602 2724967     # FlyingMarmot, fresh snow on a frozen lake
# five seconds of the two with a temperature: no rumble below 100 hertz, about as loud as each other, 8 bits a sample
clip() { ffmpeg -v error -y -ss $2 -t 5 -i $1.mp3 -ac 1 -ar 16000 -af "highpass=f=100,highpass=f=100,volume=$4" -c:a pcm_mulaw "$here/$3.wav"; }
clip 614052 5.6 cold 9dB
clip 614051 14 warm 0dB
