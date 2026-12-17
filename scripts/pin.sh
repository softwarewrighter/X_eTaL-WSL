#!/usr/bin/env bash
# Move a pin: the full SHA of a committed, pushed ref of the sibling
# repository into its pin file, then fetch and build. X_eTaL and
# X_eTaL-libraries move with the ml pin (through X_eTaL-ML's own pins),
# and the extensions' X_eTaL with the ext pin. When the two X_eTaL
# commits differ, say so: bin/xetal is X_eTaL-ML's (so Bits, B34, and
# Byte, T12, are there) while xetal-x speaks the extensions' era
# (docs/plan.md, L5). Commit the pin file on its own, after just gate
# passes.
#   scripts/pin.sh ml [REF]     # ../X_eTaL-ML (default HEAD) into XETAL_ML_COMMIT
#   scripts/pin.sh ext [REF]    # ../X_eTaL-extensions (default HEAD) into EXTENSIONS_COMMIT
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
usage='usage: pin.sh ml|ext [REF]'
pin_() { tr -d '[:space:]' < "$1"; }
which="${1:?$usage}"; shift || true
case "$which" in
  ml) repo="${XETAL_ML_REPO:-$root/../X_eTaL-ML}"; file=XETAL_ML_COMMIT ;;
  ext) repo="${EXTENSIONS_REPO:-$root/../X_eTaL-extensions}"; file=EXTENSIONS_COMMIT ;;
  *) die "$usage" ;;
esac
sha="$(git -C "$repo" rev-parse --verify "${1:-HEAD}^{commit}")"
git -C "$repo" branch -r --contains "$sha" | grep -q . || echo "pin: warning: ${sha:0:7} is on no remote branch; a fresh clone will not find it" >&2
echo "$sha" > "$root/$file"
"$root/scripts/toolchain.sh" >/dev/null
echo "pinned ${repo##*/} ${sha:0:7}: $(git -C "$repo" log -1 --format=%s "$sha")"
echo "  X_eTaL-ML's X_eTaL $(cut -c1-7 "$root/work/xetal-ml/XETAL_COMMIT"), X_eTaL-libraries $(cut -c1-7 "$root/work/xetal-ml/XETAL_LIBRARIES_COMMIT")"
echo "  X_eTaL-extensions' X_eTaL $(cut -c1-7 "$root/work/xetal-extensions/XETAL_COMMIT")"
if [ "$(pin_ "$root/work/xetal-ml/XETAL_COMMIT")" != "$(pin_ "$root/work/xetal-extensions/XETAL_COMMIT")" ]; then
  echo "pin: the two X_eTaL commits differ: bin/xetal is X_eTaL-ML's, xetal-x the extensions' (docs/plan.md, L5; docs/asks.md)" >&2
fi
echo "pin: now just gate, then commit $file on its own" >&2
