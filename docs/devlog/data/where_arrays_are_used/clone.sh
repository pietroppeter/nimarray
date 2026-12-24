#!/bin/sh
# Makes a shallow clone of every repository in libraries.json into the folder given, named
# owner_repo, for survey.py to read. About 4 GB.
#     sh clone.sh REPOS_DIR
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1" && cd "$1" || exit 1
python3 -c "import json,sys; print('\n'.join(l['repo'] for l in json.load(open(sys.argv[1]))['libraries']))" "$here/libraries.json" |
while read -r repo; do
  dir=$(echo "$repo" | tr / _)
  [ -d "$dir" ] || git clone -q --depth 1 "https://github.com/$repo" "$dir" || echo "ERROR cannot clone $repo"
done
