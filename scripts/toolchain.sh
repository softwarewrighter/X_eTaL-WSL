#!/usr/bin/env bash
# Get the toolchain at the two pins (docs/plan.md, L5): X_eTaL-ML at
# XETAL_ML_COMMIT in work/xetal-ml, then the X_eTaL and X_eTaL-libraries
# commits X_eTaL-ML pins (its XETAL_COMMIT and XETAL_LIBRARIES_COMMIT)
# in work/xetal and work/xetal-libraries; and X_eTaL-extensions at
# EXTENSIONS_COMMIT in work/xetal-extensions, then the X_eTaL commit it
# pins in work/xetal-extensions/work/xetal (its own clone: xetal-x's
# crates build on it by path). Builds the release CLI into
# target/xetal, xetal-x and the linalg extension's native library into
# target/xetal-x, links bin/xetal and bin/xetal-x, and prints both
# paths. Safe to run at any time; with nothing to do it only confirms
# the builds. The clones under work/ are pristine checkouts: never edit
# them. The two X_eTaL commits may differ (docs/plan.md, L5); the
# interpreter bin/xetal is X_eTaL-ML's, so Bits (B34) and Byte (T12)
# are there, while a program run through xetal-x speaks the extensions'
# era of the language until the ask lands (docs/asks.md).
#   scripts/toolchain.sh
# Each clone comes from the sibling checkout (../X_eTaL-ML and so on)
# when there is one, else from GitHub; XETAL_ML_SOURCE, XETAL_SOURCE,
# XETAL_LIBRARIES_SOURCE and EXTENSIONS_SOURCE override.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# checkout NAME DIR COMMIT VAR: DIR (under work/) at COMMIT, cloned from
# the sibling or GitHub. DIR may be nested (work/xetal-extensions/work/xetal).
checkout() {
  local name="$1" dir="$root/work/$2" commit="$3" var="$4" src
  src="${!var:-}"
  if [ -z "$src" ]; then
    if [ -d "$root/../$name/.git" ]; then src="$(cd "$root/../$name" && pwd)"
    else src="https://github.com/softwarewrighter/$name.git"; fi
  fi
  if [ ! -d "$dir/.git" ]; then
    mkdir -p "$(dirname "$dir")"
    echo "toolchain: cloning $name into ${dir#"$root"/}" >&2
    git clone --quiet "$src" "$dir"
  fi
  git -C "$dir" cat-file -e "$commit^{commit}" 2>/dev/null || git -C "$dir" fetch --quiet "$src" 2>/dev/null || git -C "$dir" fetch --quiet origin
  [ "$(git -C "$dir" rev-parse HEAD)" = "$commit" ] || git -C "$dir" checkout --quiet --detach "$commit"
  [ -z "$(git -C "$dir" status --porcelain)" ] || die "${dir#"$root"/} has local changes; it must be $name at ${commit:0:7}"
}

pin() { tr -d '[:space:]' < "$1"; }
ml="$(pin "$root/XETAL_ML_COMMIT")"
ext="$(pin "$root/EXTENSIONS_COMMIT")"
checkout X_eTaL-ML xetal-ml "$ml" XETAL_ML_SOURCE
checkout X_eTaL xetal "$(pin "$root/work/xetal-ml/XETAL_COMMIT")" XETAL_SOURCE
checkout X_eTaL-libraries xetal-libraries "$(pin "$root/work/xetal-ml/XETAL_LIBRARIES_COMMIT")" XETAL_LIBRARIES_SOURCE
checkout X_eTaL-extensions xetal-extensions "$ext" EXTENSIONS_SOURCE
checkout X_eTaL xetal-extensions/work/xetal "$(pin "$root/work/xetal-extensions/XETAL_COMMIT")" XETAL_SOURCE

# A stamp names the commit a binary was built from: the clone is
# pristine at the pin, so the same commit means nothing to rebuild.
built="$root/target/xetal/BUILT"
want="$(git -C "$root/work/xetal" rev-parse HEAD)"
if [ ! -x "$root/target/xetal/release/xetal" ] || [ "$(cat "$built" 2>/dev/null)" != "$want" ]; then
  export CARGO_TARGET_DIR="$root/target/xetal"
  out="$(cd "$root/work/xetal/components/cli" && cargo build -q --release -p xetal-cli 2>&1)" || { printf '%s\n' "$out" >&2; exit 1; }
  echo "$want" > "$built"
fi
mkdir -p "$root/bin"
ln -sfn ../target/xetal/release/xetal "$root/bin/xetal"

# xetal-x and the linalg extension's native library, from the
# extensions clone against its own X_eTaL. The native library lands
# beside the binary, where the loader looks for it.
built="$root/target/xetal-x/BUILT"
want="$ext $(git -C "$root/work/xetal-extensions/work/xetal" rev-parse HEAD)"
if [ ! -x "$root/target/xetal-x/release/xetal-x" ] || [ "$(cat "$built" 2>/dev/null)" != "$want" ]; then
  export CARGO_TARGET_DIR="$root/target/xetal-x"
  out="$(cd "$root/work/xetal-extensions" && cargo build -q --release -p xetal-x -p xetal-ext-linalg 2>&1)" || { printf '%s\n' "$out" >&2; exit 1; }
  echo "$want" > "$built"
fi
ln -sfn ../target/xetal-x/release/xetal-x "$root/bin/xetal-x"
echo "$root/bin/xetal"
echo "$root/bin/xetal-x"
