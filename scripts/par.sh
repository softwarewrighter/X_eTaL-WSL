#!/usr/bin/env bash
# Run a list of deterministic jobs, one process each, on every core
# (docs/plan.md, L3): xargs -P, with nproc (Linux) or sysctl -n
# hw.ncpu (macOS) for the count. A job is one line of the list,
# RESULT<TAB>COMMAND (a # comment, or an empty line, is skipped): the
# command runs from the directory par.sh runs in and must write
# RESULT; a job is skipped when RESULT already exists -- the job is
# itself responsible for removing it when its inputs change. A
# command is one line: no newlines or NULs. A failed job (a nonzero
# exit, or RESULT missing after) is named and fails the run; the
# results of the others are kept. Each job is deterministic, so the
# order the cores finish in changes nothing.
#   scripts/par.sh JOBLIST
#   scripts/par.sh -j N JOBLIST        # at most N processes
#   PAR_JOBS=N scripts/par.sh JOBLIST  # as -j
#   scripts/par.sh --self-test
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# Every core the machine has (L3): nproc on Linux, sysctl on macOS.
cores() {
  if command -v nproc >/dev/null 2>&1; then nproc
  elif command -v sysctl >/dev/null 2>&1 && sysctl -n hw.ncpu >/dev/null 2>&1; then sysctl -n hw.ncpu
  else echo 1; fi
}

# q S: S single-quoted for a shell line.
q() { printf "'%s'" "${1//\'/\'\\\'\'}"; }

# One job: run COMMAND, then expect RESULT. Names the job on failure;
# a result the failing command did write is removed, so the job runs
# again next time (only a finished job is skipped).
if [ "${1:-}" = --run ]; then
  shift; result="$1"; shift; [ "${1:-}" = -- ] && shift
  command="$*"
  if sh -c "$command"; then
    [ -e "$result" ] && exit 0
    echo "FAIL: $result ($command) produced no result" >&2
    exit 1
  fi
  rm -f "$result"
  echo "FAIL: $result ($command)" >&2
  exit 1
fi

selftest() {
  t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
  printf '%s\n' \
    "r1.txt$(printf '\t')echo one > r1.txt" \
    "r2.txt$(printf '\t')echo two > r2.txt" \
    "r3.txt$(printf '\t')echo three > r3.txt" \
    "bad.txt$(printf '\t')echo no > bad.txt && false" \
    "gone.txt$(printf '\t')echo elsewhere > other.txt" > "$t/jobs"
  out=1
  (cd "$t" && "$root/scripts/par.sh" -j 2 jobs) > "$t/run1" 2>&1 || out=$?
  [ "$out" -ne 0 ] || { echo "self-test: the failed job did not fail the run" >&2; return 1; }
  for r in r1 r2 r3; do [ -f "$t/$r.txt" ] || { echo "self-test: $r.txt was not kept" >&2; return 1; }; done
  grep -q "FAIL: bad.txt" "$t/run1" || { echo "self-test: the failed job was not named" >&2; return 1; }
  grep -q "FAIL: gone.txt" "$t/run1" || { echo "self-test: the missing result was not named" >&2; return 1; }
  # the two failing jobs run again and fail again; only the skips matter
  (cd "$t" && "$root/scripts/par.sh" -j 2 jobs) > "$t/run2" 2>&1 || true
  [ "$(grep -c '^par: skip ' "$t/run2")" = 3 ] || { echo "selftest: the finished jobs were not skipped" >&2; return 1; }
  [ "$(cores)" -ge 1 ] || return 1
  echo "par: self-test ok ($(cores) cores)"
}
[ "${1:-}" = --self-test ] && { selftest; exit $?; }

n="${PAR_JOBS:-$(cores)}"
while getopts "j:" o; do case "$o" in j) n="$OPTARG" ;; *) die "usage: par.sh [-j N] JOBLIST" ;; esac; done
shift $((OPTIND - 1))
list="${1:?usage: par.sh [-j N] JOBLIST}"
[ -f "$list" ] || die "no job list $list"
[ "$n" -ge 1 ] || die "-j must be at least 1"

tmp="$(mktemp)"; trap 'rm -f "$tmp"' EXIT
skip=0; todo=0; total=0
while IFS= read -r line; do
  case "$line" in ""|\#*) continue ;; esac
  IFS="$(printf '\t')" read -r result command <<<"$line"
  [ -n "$result" ] && [ -n "$command" ] || die "a job line is RESULT<TAB>COMMAND, not '$line'"
  total=$((total + 1))
  if [ -e "$result" ]; then skip=$((skip + 1)); echo "par: skip $result"
  else
    todo=$((todo + 1))
    printf '%s\0' "$root/scripts/par.sh --run $(q "$result") -- $(q "$command")" >> "$tmp"
  fi
done < "$list"

fail=0
if [ "$todo" -gt 0 ]; then
  # One process a job, at most n at once: each line is one argument
  # to sh -c. xargs exits 123 when any job failed; each failure has
  # already named itself.
  xargs -0 -P "$n" -n 1 sh -c < "$tmp" || fail=1
fi
# The verdict is the results, not the exit codes: name every job whose
# result is still missing.
missing=0
while IFS= read -r line; do
  case "$line" in ""|\#*) continue ;; esac
  IFS="$(printf '\t')" read -r result command <<<"$line"
  if [ ! -e "$result" ]; then
    echo "FAIL: $result ($command)" >&2; missing=$((missing + 1))
  fi
done < "$list"
[ "$missing" = 0 ] || fail=1
echo "par: $total jobs, $skip skipped, $todo run, at most $n at once$([ $fail = 0 ] && echo ', all results present' || echo ', FAILURES')"
exit $fail
