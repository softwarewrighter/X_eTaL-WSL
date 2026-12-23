#!/usr/bin/env bash
# Run a zoo: every member of its spec not yet made, through
# scripts/par.sh (one process a member), then the manifest (one line a
# member, in the spec's order), the summary, and each member's cost
# (cost.tsv: wall and CPU seconds, peak memory). A member whose record
# no longer agrees with its spec line is made again. A change of the
# programs is not noticed: remove the directory, or use another.
#   scripts/zoo.sh NAME                      # zoo/NAME/spec.tsv into work/zoo/NAME/
#   scripts/zoo.sh --spec FILE --work DIR NAME
# Each run adds to run.log: the machine, the commits, the times, what
# par.sh said. Make a spec with
#   scripts/xt run zoo/spec.xtl NAME COUNT [small]
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
usage="usage: zoo.sh [--spec FILE] [--work DIR] NAME"
spec=""; work=""; name=""
while [ $# -gt 0 ]; do
  case "$1" in
    --spec) spec="${2:?$usage}"; shift 2 ;;
    --work) work="${2:?$usage}"; shift 2 ;;
    -*) die "$usage" ;;
    *) [ -z "$name" ] || die "$usage"; name="$1"; shift ;;
  esac
done
[ -n "$name" ] || die "$usage"
cd "$root"
spec="${spec:-zoo/$name/spec.tsv}"
work="${work:-work/zoo/$name}"
[ -s "$spec" ] || die "no $spec"
"$root/scripts/toolchain.sh" >/dev/null
mkdir -p "$work"

# The jobs, one a member. $widths is four words, unquoted by design.
jobs="$work/jobs.txt"; : > "$jobs"
n=0
while IFS= read -r line; do
  IFS="$(printf '\t')" read -r id family tseed noise widths iseed dseed opt lr epochs ck zs <<<"$line"
  d="$work/$id"
  if [ -f "$d/record.tsv" ] && [ "$(cut -f1-12 "$d/record.tsv")" != "$line" ]; then rm -f "$d/record.tsv"; fi
  printf '%s\tscripts/zoo-member.sh %s %s %s %s %s %s %s %s %s %s %s %s %s\n' \
    "$d/record.tsv" "$d" "$id" "$family" "$tseed" "$noise" "$widths" "$iseed" "$dseed" "$opt" "$lr" "$epochs" "$ck" "$zs" >> "$jobs"
  n=$((n + 1))
done < "$spec"

now() { date '+%Y-%m-%d %H:%M:%S %z'; }
dirty="$(git status --porcelain -- libs zoo scripts XETAL_ML_COMMIT EXTENSIONS_COMMIT 2>/dev/null | head -1)"
{ echo "zoo: $name, $n members"
  echo "machine: $(uname -n | cut -d. -f1), $(uname -sm)"
  echo "commit: $(git rev-parse HEAD)${dirty:+ with uncommitted changes}"
  echo "X_eTaL-ML: $(cat XETAL_ML_COMMIT), X_eTaL: $(cat work/xetal-ml/XETAL_COMMIT)"
  echo "started: $(now)"; } | tee -a "$work/run.log"
status=0
scripts/par.sh "$jobs" > "$work/par.log" 2>&1 || status=$?
grep -v '^par: skip ' "$work/par.log" | tee -a "$work/run.log" || true
echo "finished: $(now)" | tee -a "$work/run.log"
[ "$status" = 0 ] || die "some members failed (above); the finished ones are kept"
rm -f "$jobs" "$work/par.log"

: > "$work/manifest.tsv"
printf 'id\twall_s\tcpu_s\tpeak_rss_bytes\n' > "$work/cost.tsv"
while IFS="$(printf '\t')" read -r id _; do
  cat "$work/$id/record.tsv" >> "$work/manifest.tsv"
  awk -F'\t' -v i="$id" 'NR == 2 { printf "%s\t%s\t%s\t%s\n", i, $4, $5, $6 }' "$work/$id/gen.tsv" >> "$work/cost.tsv"
done < "$spec"
cut -f1-12 "$work/manifest.tsv" | cmp -s - "$spec" || die "the manifest does not follow the spec"
scripts/zoo-summary.sh "$work/manifest.tsv" > "$work/summary.tsv"
echo "zoo: $work/manifest.tsv"
