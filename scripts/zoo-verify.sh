#!/usr/bin/env bash
# Make a recorded zoo again from its manifest alone and compare: the
# spec is the manifest's first 12 columns, the members are trained into
# work/zoo/NAME-again/, and every column but the wall time must agree,
# the hashes of the weights included. A committed fixture (zoo/NAME/)
# also has its weights and checkpoints compared byte for byte. Starts
# from nothing; --resume keeps the members an interrupted run finished.
#   scripts/zoo-verify.sh [--resume] NAME
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
cd "$root"
resume=0; [ "${1:-}" = --resume ] && { resume=1; shift; }
name="${1:?usage: zoo-verify.sh [--resume] NAME}"
case "$name" in *[!A-Za-z0-9_-]*) die "a zoo's name is letters, digits, dashes: not '$name'" ;; esac
manifest="zoo/$name/manifest.tsv"
[ -f "$manifest" ] || manifest="rec/zoo/$name/manifest.tsv"
[ -s "$manifest" ] || die "no manifest in zoo/$name or rec/zoo/$name"
work="work/zoo/$name-again"
[ "$resume" = 1 ] || rm -rf "$work"
mkdir -p "$work"
cut -f1-12 "$manifest" > "$work/spec.tsv"
scripts/zoo.sh --spec "$work/spec.tsv" --work "$work" "$name"
scripts/zoo-compare.sh "$manifest" "$work/manifest.tsv"
n=0
for f in zoo/"$name"/*/*.txt; do
  [ -f "$f" ] || continue
  cmp "$f" "$work/${f#zoo/"$name"/}" || die "$f is not what its line makes"
  n=$((n + 1))
done
echo "zoo-verify: $name ok ($n committed weight files compared)"
