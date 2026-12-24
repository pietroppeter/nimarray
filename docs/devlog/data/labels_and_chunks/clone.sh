#!/bin/sh
# Clones the projects this post measures, each at its newest commit, into the folder given
# (default ../ref beside the repository). sizes.py then counts their lines and records the commits.
set -e
dir="${1:-../ref}"
mkdir -p "$dir" && cd "$dir"
for repo in pydata/xarray zarr-developers/zarr-specs zarr-developers/zarr-python \
    rafaqz/DimensionalData.jl invenia/NamedDims.jl JuliaIO/Zarr.jl zarrs/zarrs data-apis/array-api; do
  name=$(basename "$repo")
  [ -d "$name" ] || git clone -q --depth 1 "https://github.com/$repo" "$name"
done
