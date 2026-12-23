#!/bin/bash
# find-gerbil.sh DIRECTORY : checks that DIRECTORY has the programs gxi and gxc of Gerbil 0.18 or later , and writes its full
# path in .gerbil , for the next make and the scripts ; .gerbil is written only when the path changes (then make compiles the
# modules again)
R=$(cd "$(dirname "$0")/.." && pwd)
G=$(cd "$1" 2>/dev/null && pwd)
line=$("$G/gxi" --version 2>/dev/null < /dev/null)      # Gerbil v18.2-... on Gambit v4.9.7-...
major=$(echo "$line" | sed -n 's/^Gerbil v\([0-9]*\)\..*/\1/p')
if [ "${major:-0}" -lt 18 ] || [ ! -x "$G/gxc" ]; then
  echo "Scheme+ for Gerbil needs Gerbil 0.18 or later : give the directory of its programs gxi and gxc : make GERBIL=/path/to/gerbil/bin" >&2
  exit 1
fi
[ "$(cat "$R/.gerbil" 2>/dev/null)" = "$G" ] || echo "$G" > "$R/.gerbil"
