#!/bin/sh
# Builds first.nim (Nim and wgpu-native) and runs it on the GPU of this machine: a Mac with Apple's chip, or a Linux on x86-64.
# On a Linux with no GPU, Mesa's software driver answers in its place (the package mesa-vulkan-drivers).
# It writes only in the folder it is given: sh on_a_machine.sh WORKFOLDER. It needs Nim, curl, unzip and a C compiler.
# mlx_beside_numpy.py is the other program, for a Mac: uv run --no-project mlx_beside_numpy.py OUT.json
set -e
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
work=${1:?a folder to work in}
case $(uname -s) in
  Darwin) build=macos-aarch64 ;;
  *) build=linux-x86_64 ;;
esac
mkdir -p "$work" && cd "$work"
[ -d wgpu ] || {
  curl -sSfL -o wgpu.zip "https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-$build-release.zip"
  unzip -q wgpu.zip -d wgpu
}
nim c -d:danger --hints:off --warnings:off "-d:wgpuHome=$PWD/wgpu" "--path:$root/src" "--nimcache:$PWD/nimcache" "-o:$PWD/first" "$here/first.nim"
./first | tee first.csv
