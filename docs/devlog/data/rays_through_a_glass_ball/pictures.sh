#!/bin/sh
# Traces the still pictures and writes them here as JPEG files (needs uv, for Pillow).
#   sh docs/devlog/data/rays_through_a_glass_ball/pictures.sh
set -eu
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
nim c --hints:off --warnings:off -d:danger --path:"$here/../../../../src" --nimcache:"$work/nc" -o:"$work/pictures" "$here/pictures.nim"
"$work/pictures" "$work"
uv run --quiet --with pillow python3 -I -c '
import sys, pathlib
from PIL import Image
for f in pathlib.Path(sys.argv[1]).glob("*.ppm"):
    Image.open(f).save(pathlib.Path(sys.argv[2]) / (f.stem + ".jpg"), quality=84, optimize=True)
' "$work" "$here"
rm -rf "$work"
ls -la "$here"/*.jpg
