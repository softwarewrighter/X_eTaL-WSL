#!/usr/bin/env bash
# File what an offline zoo run leaves in the repository (docs/plan.md,
# L8, L10), from work/zoo/NAME/ into rec/zoo/NAME/: the manifest (with
# every member's hash), the summary, the cost of each member and the
# run's log. The weights stay in work/. With --again, file the second
# run instead (scripts/zoo-verify.sh NAME): again.tsv, each member's id
# and hash as made again from the manifest, and again.log.
#   scripts/zoo-record.sh [--again] NAME
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
cd "$root"
again=0; [ "${1:-}" = --again ] && { again=1; shift; }
name="${1:?usage: zoo-record.sh [--again] NAME}"
rec="rec/zoo/$name"
mkdir -p "$rec"
if [ "$again" = 1 ]; then
  work="work/zoo/$name-again"
  scripts/zoo-compare.sh "$rec/manifest.tsv" "$work/manifest.tsv"
  cut -f1,21 "$work/manifest.tsv" > "$rec/again.tsv"
  cp "$work/run.log" "$rec/again.log"
else
  work="work/zoo/$name"
  for f in manifest.tsv summary.tsv cost.tsv run.log; do
    [ -s "$work/$f" ] || die "no $work/$f (run scripts/zoo.sh $name first)"
    cp "$work/$f" "$rec/$f"
  done
  rm -f "$rec/again.tsv" "$rec/again.log"
fi
echo "zoo-record: $rec"
