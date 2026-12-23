#!/usr/bin/env bash
# Two manifests of one zoo, compared: every column but the wall time
# (20) must be the same, the hash of the final weights included. Names
# the members that differ; fails if any does.
#   scripts/zoo-compare.sh MANIFEST AGAIN
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
a="${1:?usage: zoo-compare.sh MANIFEST AGAIN}"; b="${2:?usage: zoo-compare.sh MANIFEST AGAIN}"
[ -s "$a" ] && [ -s "$b" ] || die "a manifest is missing or empty: $a, $b"
awk -F'\t' '
  { id = $1; $20 = ""; line = $0 }
  FNR == NR { first[id] = line; n++; next }
  { m++; if (!(id in first)) { print "member " id ": only in the second"; bad++ }
    else { if (first[id] != line) { print "member " id ": differs"; bad++ } else same++; delete first[id] } }
  END { for (id in first) { print "member " id ": only in the first"; bad++ }
        printf "zoo-compare: %d and %d members, %d the same, %d different\n", n, m, same, bad
        exit bad > 0 }' "$a" "$b"
