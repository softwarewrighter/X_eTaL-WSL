#!/usr/bin/env bash
# rec/cost.tsv: cost.xtl's four modes under scripts/measure.sh, one
# after another. Offline (it reads the weights in work/zoo/large/).
#   experiments/01-accuracy-from-weights/rec/cost.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../../.."
rec=experiments/01-accuracy-from-weights/rec
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
printf 'mode\tmembers\tmultiply_adds\twall_s\tcpu_s\tpeak_rss_bytes\n' > "$t/cost"
for mode in load stats data run; do
  scripts/measure.sh "$t" "$mode" -- scripts/xt run "$rec/cost.xtl" "$mode"
  printf '%s\t48\t%s\t%s\n' "$mode" "$(cat "$t/$mode.out")" "$(awk -F'\t' 'NR == 2 { print $4 "\t" $5 "\t" $6 }' "$t/$mode.tsv")" >> "$t/cost"
done
cp "$t/cost" "$rec/cost.tsv"
