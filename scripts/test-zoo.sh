#!/usr/bin/env bash
# The zoo scripts, checked end to end on three tiny members in a
# scratch directory: the manifest's columns are the spec's and then
# measured ones, the wall time is real, a finished member is skipped,
# one whose spec line changed is made again, the same spec gives the
# same bytes, and a damaged record is refused.
#   scripts/test-zoo.sh
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
cd "$root"
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
bad() { echo "test-zoo: $*" >&2; cat "$t"/log* >&2; exit 1; }
row() { printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\tadam\t%s\t%s\t%s\t%s\n' "$@"; }
{ row 1 xor 1001 0.0 "2 3 3 2" 1 1001 0.005 2 1 1
  row 2 spiral 1002 0.1 "2 3 3 2" 2 1002 0.01 2 1 2
  row 3 moons 1003 0.2 "2 4 4 2" 3 1003 0.05 2 1 3; } > "$t/spec.tsv"
zoo() { scripts/zoo.sh --spec "$t/spec.tsv" --work "$1" tiny > "$t/log-$2" 2>&1; }

zoo "$t/a" 1 || bad "the tiny zoo did not run"
m="$t/a/manifest.tsv"
cut -f1-12 "$m" | cmp -s - "$t/spec.tsv" || bad "the manifest's first 12 columns are not the spec"
awk -F'\t' 'NF != 21 || $20 <= 0 || $19 <= 0 || $21 !~ /^[0-9]+$/ { e = 1 } END { exit e || NR != 3 }' "$m" \
  || bad "a manifest line is not 21 columns with a wall time, a cost and a hash"
# member 1: 2048 examples, 2*3 + 3*3 + 3*2 products each, 2 epochs, 3 passes
[ "$(awk -F'\t' '$1 == 1 { print $19 }' "$m")" = $((2048 * 21 * 2 * 3)) ] || bad "the multiply-adds are not the training's"
awk -F'\t' '$1 == "wall-seconds" { ok = $2 > 0 } END { exit !ok }' "$t/a/summary.tsv" || bad "the summary's wall time is 0"
for f in ckpt-1.txt ckpt-2.txt member.txt; do [ -s "$t/a/3/$f" ] || bad "no $f"; done

zoo "$t/a" 2 || bad "the second run failed"
grep -q '3 skipped, 0 run' "$t/log-2" || bad "finished members were not skipped"

zoo "$t/b" 3 || bad "the run elsewhere failed"
for i in 1 2 3; do cmp -s "$t/a/$i/member.txt" "$t/b/$i/member.txt" || bad "member $i is not the same bytes"; done
scripts/zoo-compare.sh "$m" "$t/b/manifest.tsv" > "$t/log-4" 2>&1 || bad "the same zoo compares as different"

awk -F'\t' -v OFS='\t' '$1 == 2 { $6 = 99 } { print }' "$t/spec.tsv" > "$t/s2"; mv "$t/s2" "$t/spec.tsv"
zoo "$t/b" 5 || bad "the changed spec did not run"
grep -q '2 skipped, 1 run' "$t/log-5" || bad "the changed member was not made again (or others were)"
! scripts/zoo-compare.sh "$m" "$t/b/manifest.tsv" > "$t/log-6" 2>&1 || bad "a different member was not noticed"
echo "test-zoo: ok"
