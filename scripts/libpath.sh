#!/usr/bin/env bash
# The library search path, XETAL_PATH: this repository's libs/*/src,
# then X_eTaL-ML's and X_eTaL-libraries' at the pin. Each path relative
# to BASE (default: the current directory), so goldens and messages do
# not depend on where the repository is checked out. The linalg facade
# is not here: xetal-x adds it (and the binding macro, Ffi) itself
# through --ext (scripts/xtx).
#   scripts/libpath.sh [BASE]
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
base="${1:-$PWD}"
out=""
for d in "$root"/libs/*/src "$root"/work/xetal-ml/libs/*/src "$root"/work/xetal-libraries/libs/*/src; do
  [ -d "$d" ] && out="$out:$(relpath "$d" "$base")"
done
echo "${out#:}"
