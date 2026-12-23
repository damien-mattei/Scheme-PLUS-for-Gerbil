#!/bin/bash
# run-benchmarks.sh : the benchmarks of Scheme+ for Gerbil (translated from examples/benchmarks of Scheme+ for Racket) : the
# four programs written five times (bench-scheme.scm , bench-scheme+.scm , bench-annotated+.scm , bench-infix+.scm ,
# bench-infix-annotated+.scm) , converted by curly-infix2prefix4gerbil , each program compiled by gxc , then run one after the
# other ; a table of the times (the median of 3 times in ms , bench-common.scm) by benchmark and version , and the check that
# all the versions give the same results.
# Usage : ./run-benchmarks.sh [directory]   (the converted and compiled programs are kept in the directory , by default .bench
# in this directory) ; to run on a machine at rest. BUILD=1 : only converts and compiles.
B=$(cd "$(dirname "$0")" && pwd)
R=$(cd "$B/../.." && pwd)                 # the directory of Scheme+ for Gerbil
T=${1:-$B/.bench}
mkdir -p "$T"
VERSIONS="bench-scheme bench-scheme+ bench-annotated+ bench-infix+ bench-infix-annotated+"
for v in bench-common $VERSIONS; do
  "$R/curly-infix2prefix4gerbil" "$B/$v.scm" > "$T/$v.ss" 2> "$T/$v.conv.log" || { cat "$T/$v.conv.log"; echo "$v : the conversion failed"; exit 1; }
done
cd "$T" || exit 1
"$R/tools/compile-library.sh" bench-common.ss || exit 1
for v in $VERSIONS; do "$R/tools/compile-program.sh" $v.ss $v.exe > $v.compile.log 2>&1 || { cat $v.compile.log; echo "$v : the compilation failed"; exit 1; }; done
[ -n "$BUILD" ] && exit 0
: > times.txt
for v in $VERSIONS; do ./$v.exe >> times.txt || exit 1; done
echo "Gerbil , compiled (times in ms) :"
awk -F' ; ' '
  { if (!($2 in seen)) { seen[$2] = 1; b[++nb] = $2 }
    if (!($1 in seenv)) { seenv[$1] = 1; v[++nv] = $1 }
    t[$2, $1] = $3 ; r[$2, $1] = $4 }
  END {
    for (i = 1; i <= nb; i++) {
      printf "  %s :\n", b[i]; same = "#t"
      for (j = 1; j <= nv; j++) { printf "    %-26s %6d\n", v[j], t[b[i], v[j]]; if (r[b[i], v[j]] != r[b[i], v[1]]) same = "#f" }
      printf "    same results : %s (%s)\n", same, r[b[i], v[1]]
    } }' times.txt
