#!/bin/sh
# Runs the two programs of this folder on a Mac: first.nim (Nim and wgpu-native) and mlx_beside_numpy.py (Apple's MLX).
# It writes only in the folder it is given: sh on_a_mac.sh WORKFOLDER. It needs Nim, curl, unzip, a C compiler and uv.
set -e
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
work=${1:?a folder to work in}
mkdir -p "$work" && cd "$work"
[ -d wgpu ] || {
  curl -sSfL -o wgpu.zip https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-macos-aarch64-release.zip
  unzip -q wgpu.zip -d wgpu
}
nim c -d:danger --hints:off --warnings:off "-d:wgpuHome=$work/wgpu" "--path:$root/src" "--nimcache:$work/nimcache" "-o:$work/first" "$here/first.nim"
./first | tee first-mac.csv
uv run --no-project "$here/mlx_beside_numpy.py" "$work/mlx-mac.json"
