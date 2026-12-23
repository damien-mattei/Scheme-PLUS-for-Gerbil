#!/bin/bash
# Runs a program in Scheme+ (prefix , or converted by a parser) with gxi ; its own modules are found in .compiled/lib of its
# directory (tools/compile-library.sh)
# usage : tools/run-program.sh program.ss [argument ...]
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
[ -e "$1" ] || { echo "usage : run-program.sh program.ss [argument ...]" >&2; exit 2; }
D=$(cd "$(dirname "$1")" && pwd)
[ -d "$D/.compiled/lib" ] && export GERBIL_LOADPATH="$D/.compiled/lib:$GERBIL_LOADPATH"
exec "$GXI" "$@"
