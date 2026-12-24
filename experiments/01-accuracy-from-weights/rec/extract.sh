#!/usr/bin/env bash
# rec/features.tsv from the weights in work/zoo/large/ (made by
# "just zoo large"): a header line, then extract.xtl in blocks of 50
# members, one process a block. Offline: the weights are not
# committed, the table is.
#   experiments/01-accuracy-from-weights/rec/extract.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../../.."
rec=experiments/01-accuracy-from-weights/rec
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
job() { printf '%s\tscripts/xt run %s/extract.xtl large %d %d %s >/dev/null\n' "$t/$3" "$rec" "$1" "$2" "$t/$3"; }
{ job 0 0 0000
  for lo in $(seq 1 50 1951); do job "$lo" $((lo + 49)) "$(printf '%04d' "$lo")"; done; } > "$t/jobs"
scripts/par.sh "$t/jobs"
cat "$t"/[0-9]* > "$t/table"
awk -F'\t' 'NF != 55 || (NR > 1 && $1 != NR - 1) { e = 1 } END { exit e || NR != 2001 }' "$t/table" \
  || { echo "extract: the table is not a header and 2000 members by 55" >&2; exit 1; }
cp "$t/table" "$rec/features.tsv"
