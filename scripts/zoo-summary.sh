#!/usr/bin/env bash
# A manifest's summary, a function of the manifest alone: the members,
# the training multiply-adds, the wall seconds, and the mean accuracies
# by zoo split and by task family.
#   scripts/zoo-summary.sh MANIFEST
set -euo pipefail
awk -F'\t' '
  { total++; macs += $19; wall += $20; zs[$12]++; tra[$12] += $13; va[$12] += $14; tea[$12] += $15
    tk[$2]++; ttea[$2] += $15 }
  END {
    printf "members\t%d\n", total
    printf "multiply-adds\t%.0f\n", macs
    printf "wall-seconds\t%.0f\n", wall
    for (s = 1; s <= 3; s++) if (s in zs)
      printf "split-%d\t%d members\tmean train %.4f\tmean validation %.4f\tmean test %.4f\n", s, zs[s], tra[s] / zs[s], va[s] / zs[s], tea[s] / zs[s]
    n = split("xor spiral moons", order, " ")
    for (i = 1; i <= n; i++) { t = order[i]; if (t in tk) printf "task %s\t%d members\tmean test %.4f\n", t, tk[t], ttea[t] / tk[t] }
  }' "${1:?usage: zoo-summary.sh MANIFEST}"
