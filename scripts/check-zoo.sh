#!/usr/bin/env bash
# The zoos the repository holds (docs/plan.md, L8, L9). Every record,
# the committed fixture's (zoo/fixture/) and the offline runs'
# (rec/zoo/NAME/), is complete: its manifest follows its spec
# (zoo/NAME/spec.tsv), 21 columns a line, no id twice, all three zoo
# splits present, and its summary is the manifest's. An offline run's
# second run (again.tsv) gave every member the same hash. The fixture
# is also trained again here and compared byte for byte.
#   scripts/check-zoo.sh
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
cd "$root"
record() { # DIR SPEC
  local m="$1/manifest.tsv"
  [ -s "$m" ] && [ -s "$2" ] || die "$1: no manifest, or no $2"
  cut -f1-12 "$m" | cmp -s - "$2" || die "$1: the manifest does not follow $2"
  awk -F'\t' 'NF != 21 || $21 !~ /^[0-9]+$/ || $20 <= 0 || ($1 in seen) { print "line " NR; e = 1 } { seen[$1]; z[$12] }
    END { exit e || !((1 in z) && (2 in z) && (3 in z)) }' "$m" || die "$1: the manifest is not complete"
  scripts/zoo-summary.sh "$m" | cmp -s - "$1/summary.tsv" || die "$1: the summary does not follow from the manifest"
}
record zoo/fixture zoo/fixture/spec.tsv
for f in member ckpt-25 ckpt-50; do
  [ "$(ls zoo/fixture/*/"$f.txt" | wc -l)" -eq "$(wc -l < zoo/fixture/spec.tsv)" ] || die "zoo/fixture: a $f.txt is missing"
done
n=0
for d in rec/zoo/*/; do
  [ -d "$d" ] || continue
  d="${d%/}"; name="${d##*/}"
  record "$d" "zoo/$name/spec.tsv"
  for f in cost.tsv run.log again.tsv again.log; do [ -s "$d/$f" ] || die "$d: no $f"; done
  [ "$(wc -l < "$d/cost.tsv")" -eq $(($(wc -l < "$d/manifest.tsv") + 1)) ] || die "$d: cost.tsv is not one line a member"
  cut -f1,21 "$d/manifest.tsv" | cmp -s - "$d/again.tsv" || die "$d: the second run's hashes differ"
  n=$((n + 1))
done
scripts/zoo-verify.sh fixture > work/zoo/fixture-verify.log 2>&1 || { cat work/zoo/fixture-verify.log >&2; die "the fixture is not what its manifest makes"; }
echo "check-zoo: ok (the fixture made again the same; $n offline record$([ $n = 1 ] || echo s) complete)"
