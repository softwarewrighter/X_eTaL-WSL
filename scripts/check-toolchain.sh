#!/usr/bin/env bash
# Check the toolchain at the two pins (docs/plan.md, L5): the CLI
# builds, answers, reports the X_eTaL commit X_eTaL-ML pins; a standard
# library, a library of X_eTaL-ML (NN) and one of X_eTaL-libraries
# (Check, Matrix) load; xetal-x answers with the linalg extension (its
# interpreter is the extensions' X_eTaL, which may be older than
# bin/xetal's).
#   scripts/check-toolchain.sh
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
"$root/scripts/toolchain.sh" >/dev/null
xetal="$root/bin/xetal"
xetalx="$root/bin/xetal-x"
short="$(cut -c1-7 "$root/work/xetal-ml/XETAL_COMMIT")"
shortx="$(cut -c1-7 "$root/work/xetal-extensions/XETAL_COMMIT")"
expect() { [ "$2" = "$3" ] || die "$1 gave '$2', expected '$3'"; }
expect eval "$("$xetal" eval -e "'+ r_/_2 2 3 r_eshape r_ange 6")" "6 15"
"$xetal" --version | grep -q "$short" || die "xetal --version does not report $short"
expect Stats "$("$root/scripts/xt" eval -e '"s:" u_se< "Stats"
s:m_ean 1 2 3 4')" "2.5"
expect NN "$("$root/scripts/xt" eval -e '"nn:" u_se< "NN"
nn:a_rgmax 2 3 r_eshape 0.1 0.7 0.2 0.5 0.1 0.4')" "2 1"
expect Check "$("$root/scripts/xt" eval -e '"k:" u_se< "Check"
6 k:i_s 2 * 3')" "ok"
expect Matrix "$("$root/scripts/xt" eval -e '"mx:" u_se< "Matrix"
mx:t_race mx:i_dentity 3')" "3"
"$xetalx" --version | grep -q "$shortx" || die "xetal-x --version does not report the extensions' X_eTaL $shortx"
expect Linalg "$("$root/scripts/xtx" eval -e '"la:" u_se< "Linalg"
la:s_vdS 2 2 r_eshape 3.0 0.0 0.0 4.0')" "4.0 3.0"
echo "check-toolchain: ok (X_eTaL-ML $(cut -c1-7 "$root/XETAL_ML_COMMIT"), X_eTaL $short, X_eTaL-libraries $(cut -c1-7 "$root/work/xetal-ml/XETAL_LIBRARIES_COMMIT"); X_eTaL-extensions $(cut -c1-7 "$root/EXTENSIONS_COMMIT"), its X_eTaL $shortx)"
