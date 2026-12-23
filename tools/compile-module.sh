#!/bin/sh
# compile-module.sh GXC FILE.ss : compiles a module ; the output of gxc (the names of its temporary files) is written only
# when the compilation fails (gxc can write an error and exit with 0)
out=$("$1" "$2" 2>&1); code=$?
case "$out" in *'*** ERROR'*) code=1 ;; esac
[ $code = 0 ] || printf '%s\n' "$out" >&2
exit $code
