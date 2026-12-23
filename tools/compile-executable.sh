#!/bin/bash
# Compiles a program of this repository that has a procedure main (a converter) and makes an executable
# usage : tools/compile-executable.sh program.ss executable
# gxc writes its intermediate files next to the executable : they are kept in a temporary directory.
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
T=$(mktemp -d "${TMPDIR:-/tmp}/scheme+gerbil.XXXXXX")
put_locks_aside "$T"
export GERBIL_LOADPATH="$GERBIL_PATH/lib" GERBIL_PATH="$T/out"
log=$("$GXC" -exe -o "$T/executable" "$1" 2>&1 < /dev/null); code=$?
case "$log" in *'*** ERROR'*) code=1 ;; esac
if [ $code = 0 ] && [ -x "$T/executable" ]; then cp "$T/executable" "$2"; else printf '%s\n' "$log" >&2; exit 1; fi
