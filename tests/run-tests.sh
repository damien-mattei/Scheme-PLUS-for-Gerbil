#!/bin/bash
# run-tests.sh : the tests of Scheme+ for Gerbil
# each tests/<name>+.scm (Scheme+) is converted by curly-infix2prefix4gerbil (sweet-infix2prefix4gerbil for the files
# <name>-sweet+.scm , written in sweet-expressions) , then run by gxi as a script (default) or compiled by gxc -exe
# and run (--compiled) , 4 tests at the same time ; the failed checks are printed (tests/rackunit.sls) , then the counts of each
# test ; the known differences of Gerbil (tests/gerbil-differences.scm) are counted apart. Then the test suite of the
# sweet-expression reader (run-sweet-testsuite.ss) when all the tests are run.
# test-syntax-objects is run only as a script : a compiled program of Gerbil has not the expander.
# Usage : tests/run-tests.sh [--compiled] [name ...]   (default : all the tests)
R=$(cd "$(dirname "$0")/.." && pwd)
. "$R/tools/env.sh"
mode=script
[ "$1" = --compiled ] && { mode=compiled; shift; }
OUT=$R/tests/.out
mkdir -p "$OUT"
export R OUT mode GXI GXC
one() {
  local n=$1 parser program
  if [ $n = run-sweet-testsuite ]; then
    cp "$R/tests/run-sweet-testsuite.ss" "$OUT/"
  else
    case $n in *-sweet) parser=sweet-infix2prefix4gerbil ;; *) parser=curly-infix2prefix4gerbil ;; esac
    (cd "$R/tests" && "$R/$parser" $n+.scm > "$OUT/$n.ss" 2> "$OUT/$n.err") || { echo "$n : conversion failed" ; tail -5 "$OUT/$n.err" ; return 1 ; }
  fi
  if [ $mode = compiled ]; then
    "$R/tools/compile-program.sh" "$OUT/$n.ss" "$OUT/$n.exe" > "$OUT/$n.comp" 2>&1 \
      || { echo "$n : compilation failed" ; grep -v '^$' "$OUT/$n.comp" | head -6 ; return 1 ; }
    (cd "$R/tests" && "$OUT/$n.exe" < /dev/null)
  else
    (cd "$R/tests" && "$GXI" "$OUT/$n.ss" < /dev/null)
  fi
}
export -f one
names="$*"
[ -z "$names" ] && names="$(cd "$R/tests" && ls *+.scm | sed 's/+\.scm$//' | if [ $mode = compiled ]; then grep -v '^test-syntax-objects$'; else cat; fi) run-sweet-testsuite"
run() { one $1 > "$OUT/$1.out" 2>&1; echo $? > "$OUT/$1.exit"; }
export -f run
echo $names | tr ' ' '\n' | xargs -P 4 -I{} bash -c 'run {}'
status=0
for n in $names; do
  if [ $n = run-sweet-testsuite ]; then grep "tests ," "$OUT/$n.out" || cat "$OUT/$n.out"; else cat "$OUT/$n.out"; fi
  [ "$(cat "$OUT/$n.exit")" = 0 ] || { echo "$n : exit code $(cat "$OUT/$n.exit")"; status=1; }
done
exit $status
