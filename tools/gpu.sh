#!/bin/sh
# Nim with the GPU backend (decision 0121): fetches wgpu-native, the C library of WebGPU, the first time, then runs `nim`
# with the flags the backend needs and the arguments it is given.
#   sh tools/gpu.sh r tests/all.nim                  # the whole suite, every test on this backend too
#   sh tools/gpu.sh r tests/gpu/test_gpu.nim
#   sh tools/gpu.sh c -d:danger my_program.nim       # a program that uses it
#   sh tools/gpu.sh --flags                          # only the flags: for Nimony, nimony c $(sh tools/gpu.sh --flags) my_program.nim
# On a Mac the GPU is reached through Metal, and on Linux through Vulkan. On a Linux with no GPU, Mesa's lavapipe plays one with the
# processor: apt install mesa-vulkan-drivers. (On Windows it is DirectX: the backend knows how, this script has not been tried.)
set -e
here=$(cd "$(dirname "$0")/.." && pwd)
version=v29.0.1.1
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) file=linux-x86_64; sum=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a ;;
  Linux-aarch64) file=linux-aarch64; sum=015fcdf1dbae82e614a783cc38017e5399ae0927a889fe9b69c9b664bc61b47a ;;
  Darwin-arm64) file=macos-aarch64; sum=a5797a37b1adf720bcd5dcffb291edbbd5b7b14be0a3874c28e6393a655a7a3e ;;
  Darwin-x86_64) file=macos-x86_64; sum=8e2f7378548ddd0e2cf21e7d864dda46e953f0af724855a33778b85ead206d41 ;;
  *) echo "gpu.sh: no wgpu-native for $(uname -sm)" >&2; exit 1 ;;
esac

# The archive of the release, into deps/wgpu/<version> (not committed), if it is the one that was tried here
wgpu="$here/deps/wgpu/$version-$file"
if [ ! -f "$wgpu/include/webgpu/wgpu.h" ]; then
  echo "fetching wgpu-native $version" >&2
  mkdir -p "$wgpu"
  curl -sSfL --retry 4 -o "$wgpu/release.zip" \
    "https://github.com/gfx-rs/wgpu-native/releases/download/$version/wgpu-$file-release.zip"
  got=$( (sha256sum "$wgpu/release.zip" 2>/dev/null || shasum -a 256 "$wgpu/release.zip") | cut -d' ' -f1)
  [ "$got" = "$sum" ] || { echo "gpu.sh: the archive of wgpu-native is not the one expected ($got)" >&2; exit 1; }
  unzip -q -o "$wgpu/release.zip" -d "$wgpu"
  rm "$wgpu/release.zip"
fi

flags="--path:$here/src --path:$here/tests/gpu -d:narryBackends=gpu -d:narryWgpu=$wgpu"
if [ "$1" = "--flags" ]; then echo "$flags"; exit 0; fi
command=$1
shift
exec nim "$command" "--path:$here/src" "--path:$here/tests/gpu" -d:narryBackends=gpu "-d:narryWgpu=$wgpu" "$@"
