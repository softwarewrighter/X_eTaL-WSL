#!/usr/bin/env bash
# One zoo member, made and recorded (docs/plan.md, L8, L10): trains the
# member (zoo/gen.xtl) into DIR under scripts/measure.sh, then writes
# DIR/record.tsv, its manifest line with the measured wall seconds in
# column 20 (X_eTaL has no clock). The record is the job's result: it
# exists, the member is done. The arguments after DIR are the spec's
# columns in order, the widths as four words.
#   scripts/zoo-member.sh DIR ID FAMILY TSEED NOISE W1 W2 W3 W4 ISEED DSEED OPT LR EPOCHS CKPT ZSPLIT
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
[ $# = 16 ] || die "expected DIR and 15 spec words, got $#"
cd "$root"
d="$1"
mkdir -p "$d"
scripts/measure.sh "$d" gen -- scripts/xt run zoo/gen.xtl "$@" || { cat "$d/gen.err" >&2; exit 1; }
wall="$(awk -F'\t' 'NR == 2 { print $4 }' "$d/gen.tsv")"
awk -F'\t' -v OFS='\t' -v w="$wall" '{ $20 = w; print }' "$d/line.tsv" > "$d/record.tmp"
mv "$d/record.tmp" "$d/record.tsv"
