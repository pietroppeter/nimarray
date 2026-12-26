#!/bin/sh
# Both programs on a Mac: sh on_a_mac.sh WORKFOLDER
set -e
here=$(cd "$(dirname "$0")" && pwd)
sh "$here/on_a_machine.sh" "$1"
cp "$1/first.csv" "$1/first-mac.csv"
uv run --no-project "$here/mlx_beside_numpy.py" "$1/mlx-mac.json"
