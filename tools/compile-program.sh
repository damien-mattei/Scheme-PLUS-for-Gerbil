#!/bin/bash
# Compiles a program in Scheme+ (prefix , or converted by a parser) with gxc and makes an executable
# usage : tools/compile-program.sh program.ss [executable]   (by default program.exe)
# The modules of the program itself , compiled by tools/compile-library.sh , are found in .compiled/lib of its directory.
# The program is compiled as a module , in a temporary directory ; a module that only imports it gives the procedure main
# that gxc -exe wants : the program runs when the module is loaded.
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
[ -e "$1" ] || { echo "usage : compile-program.sh program.ss [executable]" >&2; exit 2; }
out=${2:-${1%.ss}.exe}; case "$out" in /*) ;; *) out="$PWD/$out" ;; esac
T=$(mktemp -d "${TMPDIR:-/tmp}/scheme+gerbil.XXXXXX")
[ -d "$(dirname "$1")/.compiled/lib" ] && MORE=$(cd "$(dirname "$1")/.compiled/lib" && pwd):
cp "$1" "$T/schemeplusprogram.ss"
printf '%s\n' 'prelude: :gerbil/core' '(import "schemeplusprogram")' '(export main)' '(define (main . arguments) (void))' > "$T/schemeplusmain.ss"
put_locks_aside "$T"
cd "$T" || exit 1
export GERBIL_LOADPATH="$MORE$GERBIL_PATH/lib" GERBIL_PATH="$T/out"
log=$("$GXC" schemeplusprogram.ss 2>&1 < /dev/null && "$GXC" -exe -o "$out" schemeplusmain.ss 2>&1 < /dev/null); code=$?
case "$log" in *'*** ERROR'*) code=1 ;; esac
[ $code = 0 ] || printf '%s\n' "$log" >&2
exit $code
