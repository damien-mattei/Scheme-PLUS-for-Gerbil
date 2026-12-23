#!/bin/bash
# Compiles a library of a program (a module of Gerbil , converted by a parser from a library or a define-library) , in
# .compiled/lib of its directory , where tools/run-program.sh and tools/compile-program.sh find it
# usage : tools/compile-library.sh library.ss   (from the directory of the program ; my/library.ss for (my library))
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
[ -e "$1" ] || { echo "usage : compile-library.sh library.ss" >&2; exit 2; }
export GERBIL_LOADPATH="$PWD/.compiled/lib:$GERBIL_PATH/lib" GERBIL_PATH="$PWD/.compiled"
mkdir -p "$GERBIL_PATH/lib"
log=$("$GXC" "$1" 2>&1 < /dev/null); code=$?
case "$log" in *'*** ERROR'*) code=1 ;; esac
[ $code = 0 ] || printf '%s\n' "$log" >&2
exit $code
