#!/bin/sh
# The dependencies of the modules , for the Makefile : for each file x.ss given , the line
#   .compiled/lib/x.ssi: x.ss .compiled/lib/<imported module>.ssi ...
# from the words :Scheme+/... , :SRFI-105/... , :SRFI-110/... , :tests/... of the import form , out of the comments
for f in "$@"; do
  m=${f%.ss}
  printf '.compiled/lib/%s.ssi: %s' "$m" "$f"
  sed 's/;.*//' "$f" | sed -n '/^(import/,/^$/p' | tr ' ()\t' '\n\n\n\n' | grep -E '^:(Scheme\+|SRFI-105|SRFI-110|tests)(/|$)' |
    sort -u | sed 's/^:\(.*\)$/ .compiled\/lib\/\1.ssi/' | tr -d '\n'
  printf '\n'
done
