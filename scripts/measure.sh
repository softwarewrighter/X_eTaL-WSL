#!/usr/bin/env bash
# What one command costs (docs/plan.md, L10): wall time, CPU time,
# peak memory, and energy where the machine exposes it. Runs COMMAND
# with its output kept (DIR/LABEL.out and .err), writes DIR/LABEL.tsv
# (label, command, exit, wall seconds, CPU seconds, peak RSS bytes,
# energy joules -- "unavailable" when the counters are root only, as
# Intel RAPL usually is), and exits with the command's own status.
# GNU time does the measuring on Linux (the time package: on Arch,
# sudo pacman -S time), BSD time on macOS. The RAPL counters wrap on
# long runs; the delta is the joules the command took.
#   scripts/measure.sh DIR LABEL -- COMMAND...
#   scripts/measure.sh --self-test
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# The packages' energy counters, in microjoules, one line a package;
# empty when they are not readable (root only).
energy() {
  local d before after delta sum=0
  for d in /sys/class/powercap/intel-rapl:[0-9]*/energy_uj; do
    [ -r "$d" ] || continue
    before="$(cat "$d" 2>/dev/null)" || continue
    after="$(cat "$d" 2>/dev/null)" || continue
    delta=$((after - before)); [ "$delta" -lt 0 ] && delta=0
    sum=$((sum + delta))
  done
  case "$sum" in 0) echo "" ;; *) echo "$sum" ;; esac
}

# run DIR LABEL COMMAND: measure, write DIR/LABEL.tsv, return the
# command's status.
run() {
  local dir="$1" label="$2" command="$3" out t wall cpu peak e0 e1 energy_j status
  command="${command//$'\t'/ }"
  mkdir -p "$dir"
  out="$dir/$label.time"
  e0="$(energy)"
  status=0
  if [ "$(uname)" = Darwin ]; then
    /usr/bin/time -l -o "$out" sh -c "$command" > "$dir/$label.out" 2> "$dir/$label.err" || status=$?
    read -r wall cpu peak <<EOF
$(awk '{ for (i = 1; i <= NF; i++) if ($i == "real") wall = $(i - 1); if ($i == "user") u = $(i - 1); if ($i == "sys") s = $(i - 1) } /^[ \t]*[0-9]+ +maximum resident set size/ { peak = $1 } END { printf "%.3f %.3f %d\n", wall, u + s, peak }' "$out")
EOF
  else
    [ -x /usr/bin/time ] || die "GNU time is missing: on Arch, sudo pacman -S time"
    /usr/bin/time -v -o "$out" sh -c "$command" > "$dir/$label.out" 2> "$dir/$label.err" || status=$?
    read -r wall cpu peak <<EOF
$(awk '/User time \(seconds\):/ { u = $NF } /System time \(seconds\):/ { s = $NF } /Elapsed \(wall clock\) time/ { n = split($NF, t, ":"); wall = t[n] + 60 * t[n - 1] + (n > 2 ? 3600 * t[n - 2] : 0) } /Maximum resident set size/ { peak = $NF * 1024 } END { printf "%.3f %.3f %d\n", wall, u + s, peak }' "$out")
EOF
  fi
  e1="$(energy)"
  if [ -n "$e0" ] && [ -n "$e1" ]; then energy_j="$((e1 - e0))"; else energy_j="unavailable"; fi
  printf 'label\tcommand\texit\twall_s\tcpu_s\tpeak_rss_bytes\tenergy_j\n' > "$dir/$label.tsv"
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$label" "$command" "$status" "$wall" "$cpu" "$peak" "$energy_j" >> "$dir/$label.tsv"
  return "$status"
}

selftest() {
  t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
  run "$t" ok 'sleep 0.2' || { echo "self-test: sleep failed" >&2; return 1; }
  awk -F'\t' 'NR != 2 { next } { exit !($1 == "ok" && $3 == 0 && $4 >= 0.15 && $5 >= 0 && $6 > 0 && ($7 == "unavailable" || $7 >= 0)) }' "$t/ok.tsv" \
    || { echo "self-test: ok.tsv is wrong:"; cat "$t/ok.tsv"; return 1; }
  status=0
  run "$t" fail 'exit 7' || status=$?
  [ "$status" = 7 ] || { echo "self-test: the command's status did not come through ($status)" >&2; return 1; }
  awk -F'\t' 'NR != 2 { next } { exit !($3 == 7) }' "$t/fail.tsv" || { echo "self-test: fail.tsv is wrong:"; cat "$t/fail.tsv"; return 1; }
  echo "measure: self-test ok"
}
[ "${1:-}" = --self-test ] && { selftest; exit $?; }

usage='usage: measure.sh DIR LABEL -- COMMAND...'
dir="${1:?$usage}"; label="${2:?$usage}"
[ "${3:-}" = -- ] || die "$usage"
shift 3
[ $# -gt 0 ] || die "$usage"
command="$*"
case "$label" in *[!A-Za-z0-9._-]*) die "a label is letters, digits, dots, dashes: not '$label'" ;; esac
run "$dir" "$label" "$command"
