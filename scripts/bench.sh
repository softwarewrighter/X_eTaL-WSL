#!/usr/bin/env bash
# The speed budget, measured (docs/plan.md, L2, L3, L10, L12): every
# row of the plan's table, plus linalg against Matrix's Jacobi, Bits,
# determinism run to run, and par.sh's scaling. One measure.sh record
# (label.tsv/.out/.err/.time) a measurement, in rec/bench/<host>/ --
# each machine its own directory, so a run here never overwrites
# another machine's records; the program sources stay in rec/bench/.
# The summary.tsv is rebuilt from the records at the end. A label
# with a record is skipped (BENCH_FORCE=1 reruns everything). A row
# whose command failed or timed out is a result like any other (the
# exit is in the record): Matrix's Jacobi at 128 and 512 carry 600 s
# timeouts, and not finishing in them is the measurement. Takes about
# 25 minutes on the Arch machine when nothing is skipped.
#   scripts/bench.sh
#   BENCH_FORCE=1 scripts/bench.sh
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
cd "$root"
host="$(uname -n | cut -d. -f1)"
rec="$root/rec/bench/$host"
summary="$rec/summary.tsv"
mkdir -p "$rec"

# measure LABEL COMMAND...: one measurement into its record. The
# command runs from the repository root; its exit status is recorded,
# never fatal to the suite.
measure() {
  local label="$1"; shift
  if [ "${BENCH_FORCE:-}" != 1 ] && [ -f "$rec/$label.tsv" ]; then
    echo "bench: skip $label (recorded)"
    return 0
  fi
  scripts/measure.sh "$rec" "$label" -- "$@" || true
}

echo "bench: the matrix product, '+ '* i_nner"
measure matmul-zoo-1000x2x20  scripts/xt run rec/bench/matmul.xtl 1000 2 20 500
measure matmul-zoo-1000x20x20 scripts/xt run rec/bench/matmul.xtl 1000 20 20 20
measure matmul-zoo-1000x20x2  scripts/xt run rec/bench/matmul.xtl 1000 20 2 500
measure matmul-64             scripts/xt run rec/bench/matmul.xtl 64 64 64 200
measure matmul-256            scripts/xt run rec/bench/matmul.xtl 256 256 256 5
measure matmul-1024           scripts/xt run rec/bench/matmul.xtl 1024 1024 1024 1

echo "bench: linalg (xetal-x) against Matrix's Jacobi"
measure linalg-eig-16    scripts/xtx run rec/bench/linalg.xtl 16
measure linalg-eig-32    scripts/xtx run rec/bench/linalg.xtl 32
measure linalg-eig-128   scripts/xtx run rec/bench/linalg.xtl 128
measure linalg-eig-512   scripts/xtx run rec/bench/linalg.xtl 512
measure jacobi-16        scripts/xt  run rec/bench/jacobi.xtl 16
measure jacobi-32        scripts/xt  run rec/bench/jacobi.xtl 32
measure jacobi-128       timeout 600 scripts/xt run rec/bench/jacobi.xtl 128
measure jacobi-512       timeout 600 scripts/xt run rec/bench/jacobi.xtl 512
measure cross-16         scripts/xtx run rec/bench/cross.xtl 16
measure cross-32         scripts/xtx run rec/bench/cross.xtl 32

echo "bench: Bits (B34) on this pin"
measure bits             scripts/xt run rec/bench/bits.xtl 32000 10

echo "bench: one small MLP, trained with Optim"
measure mlp-100          scripts/xt run rec/bench/mlp.xtl 100

echo "bench: the floating-point primitives"
measure floats           scripts/xt run rec/bench/floats.xtl

echo "bench: determinism, run to run (the same bytes or a FAIL line)"
if [ "${BENCH_FORCE:-}" != 1 ] && [ -f "$rec/mlp-100.rerun" ]; then
  echo "bench: skip determinism (recorded)"
else
  scripts/xt run rec/bench/mlp.xtl 100 > "$rec/mlp-100.rerun" 2> "$rec/mlp-100.rerun.err"
  cmp -s "$rec/mlp-100.out" "$rec/mlp-100.rerun" \
    && echo "determinism: mlp-100 identical run to run" \
    || { echo "determinism: FAIL, mlp-100 differs run to run"; diff "$rec/mlp-100.out" "$rec/mlp-100.rerun" | head -5; exit 1; }
fi

echo "bench: par.sh scaling, the same 48 jobs at every width"
jobs="$rec/jobs-par.txt"
scr="$rec/par-scratch"
if [ "${BENCH_FORCE:-}" != 1 ] && [ -f "$rec/par-j48.tsv" ]; then
  echo "bench: skip par.sh scaling (recorded)"
else
  rm -rf "$scr"; mkdir -p "$scr"
  : > "$jobs"
  for i in $(seq 1 48); do
    printf 'j%03d.txt\tscripts/xt run rec/bench/matmul.xtl 128 128 128 3 > %s/j%03d.txt\n' "$i" "$scr" "$i" >> "$jobs"
  done
  for j in 1 2 4 8 16 24 48; do
    rm -f "$scr"/j*.txt
    measure "par-j$j" scripts/par.sh -j "$j" "$jobs"
  done
  rm -rf "$scr" "$jobs"
fi

# The summary, rebuilt from the records every run.
printf 'host\tlabel\tcommand\texit\twall_s\tcpu_s\tpeak_rss_bytes\tenergy_j\n' > "$summary"
for f in "$rec"/[a-z]*.tsv; do
  case "$(basename "$f")" in summary.tsv) continue ;; esac
  awk -F'\t' -v h="$host" -v l="$(basename "$f" .tsv)" 'NR == 2 { printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n", h, l, $2, $3, $4, $5, $6, $7 }' "$f" >> "$summary"
done
echo "bench: done -- $summary"
