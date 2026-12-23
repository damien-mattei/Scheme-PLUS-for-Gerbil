# the environment of the scripts of Scheme+ for Gerbil : GERBIL_HOME is the directory of Gerbil (written by make in
# .gerbil) ; the compiled modules are in .compiled/lib of this repository (not in ~/.gerbil)
SCHEMEPLUS=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
GERBIL_BIN=${GERBIL_BIN:-$(cat "$SCHEMEPLUS/.gerbil" 2>/dev/null)}
[ -n "$GERBIL_BIN" ] || GERBIL_BIN=$(dirname "$(command -v gxi)")
export GERBIL_PATH="$SCHEMEPLUS/.compiled" GERBIL_LOADPATH="$SCHEMEPLUS/.compiled/lib${GERBIL_LOADPATH:+:$GERBIL_LOADPATH}"
GXI="$GERBIL_BIN/gxi"; GXC="$GERBIL_BIN/gxc"

# gxc -exe waits for ever for the lock file of an object file left by a compilation that was interrupted : when no gxc runs ,
# these locks are put aside in the directory given
put_locks_aside() {
  pgrep -x gxc > /dev/null && return
  local l; for l in "$SCHEMEPLUS"/.compiled/lib/static/*.lock; do [ -e "$l" ] && mv "$l" "$1/"; done
  return 0
}
