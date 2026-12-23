# X_eTaL-WSL tasks. Recipes call scripts/*.sh, which hold the logic and
# work without just too. `just` alone lists the recipes.

set positional-arguments

# List the recipes
default:
    @just --list

# The gate: toolchain, templates, libraries, experiments, parallel, zoos, measurement, languages, spelling, CHANGES.md, markdown
gate:
    scripts/gate.sh

# Get X_eTaL-ML at XETAL_ML_COMMIT and the X_eTaL and X_eTaL-libraries it pins (work/), build xetal (bin/xetal); X_eTaL-extensions at EXTENSIONS_COMMIT and the X_eTaL it pins, build xetal-x and linalg (bin/xetal-x)
xetal:
    @scripts/toolchain.sh

# Move a pin to a committed, pushed ref of the sibling (default HEAD); then just gate and commit the pin file on its own
pin which ref="HEAD":
    scripts/pin.sh "$1" "$2"

# The commits in use and the binaries' own reports
xetal-version:
    @scripts/toolchain.sh >/dev/null
    @echo "X_eTaL-ML         $(cat XETAL_ML_COMMIT)"
    @echo "  X_eTaL          $(cat work/xetal-ml/XETAL_COMMIT)"
    @echo "  X_eTaL-libraries $(cat work/xetal-ml/XETAL_LIBRARIES_COMMIT)"
    @echo "X_eTaL-extensions  $(cat EXTENSIONS_COMMIT)"
    @echo "  X_eTaL          $(cat work/xetal-extensions/XETAL_COMMIT)"
    @bin/xetal --version
    @bin/xetal-x --version

# Check the toolchain: builds, answer, reports its commit; Stats, NN, Check and Matrix load; linalg answers through xetal-x
check-xetal:
    scripts/check-toolchain.sh

# Evaluate an expression with every library on XETAL_PATH: just eval "'+ r_/ 1 2 3"
eval expr:
    @scripts/xt eval -e "$1"

# Evaluate an expression with the linalg extension too, as eval does (an expression with several statements embeds newlines, as in CLAUDE.md)
eval-x expr:
    @scripts/xtx eval -e "$1"

# Run a program with every library on XETAL_PATH (--seed 1, as the tests run): just run prog.xtl
run file:
    @scripts/xt run "$1"

# Run a program with the linalg extension too: just run-x prog.xtl
run-x file:
    @scripts/xtx run "$1"

# The library search path: export XETAL_PATH="$(just path)"
path:
    @scripts/libpath.sh

# The libraries with their aliases and summaries
libs:
    @scripts/libs.sh table

# Start a library from templates/Library: just new-lib Mlp m: "an MLP as a value"
new-lib name alias summary:
    scripts/new-lib.sh "$1" "$2" "$3"

# Run a library's test programs (or one): just run-lib Mlp basics
run-lib name prog="":
    @scripts/run-lib.sh "$1" ${2:+"$2"}

# Run a library's demos (or one): just demo-lib Mlp
demo-lib name prog="":
    @scripts/run-lib.sh --demos "$1" ${2:+"$2"}

# Test one library's baselines
test-lib name:
    scripts/test-libs.sh "$1"

# Accept one library's current output as its baselines (review the diff!)
bless-lib name:
    XETAL_BLESS=1 scripts/test-libs.sh "$1"

# Run every library's ## >> doc examples (or the named ones)
doc-test *names:
    scripts/doc-test.sh "$@"

# The experiments, in order
experiments:
    @scripts/experiments.sh list

# Start an experiment from templates/Experiment: just new-exp 01 interpolate "Interpolate" "what it asks"
new-exp num slug title summary:
    scripts/new-experiment.sh "$1" "$2" "$3" "$4"

# Run an experiment's programs (or one): just run-exp 01
run-exp exp prog="":
    @scripts/run-experiment.sh "$1" ${2:+"$2"}

# An experiment as a notebook: each statement, then its output
show-exp exp prog="":
    @scripts/run-experiment.sh --echo "$1" ${2:+"$2"}

# Test one experiment's baselines
test-exp exp:
    scripts/test-experiments.sh "$1"

# Accept one experiment's current output as its baselines (review the diff!)
bless-exp exp:
    XETAL_BLESS=1 scripts/test-experiments.sh "$1"

# Every library and experiment against its baselines
test:
    scripts/test-libs.sh
    scripts/test-experiments.sh

# Run a job list on every core (one process a job, a result file a job): just par jobs.txt
par jobs="jobs.txt" j="":
    @scripts/par.sh ${j:+"-j $j"} "$1"

# What one command costs (wall, CPU, peak memory, energy): just measure rec/bench 01-matmul "xetal eval -e '+ r_/ 1 2 3'"
measure dir label command:
    @scripts/measure.sh "$1" "$2" -- "$3"

# The speed budget, measured (rec/bench/<host>/; about 25 min; BENCH_FORCE=1 reruns)
bench:
    scripts/bench.sh

# Train every member of a zoo not yet made, one process a core, into work/zoo/NAME: just zoo fixture
zoo name:
    scripts/zoo.sh "$1"

# Make a zoo again from its manifest and compare every hash: just zoo-verify fixture
zoo-verify name:
    scripts/zoo-verify.sh "$1"

# The zoo scripts on a tiny zoo, the fixture made again, every offline record complete
check-zoo:
    scripts/test-zoo.sh
    scripts/check-zoo.sh

# The templates and the scripts that use them, checked together
selftest:
    scripts/selftest.sh

# American spellings only
check-spelling:
    scripts/check-spelling.sh --self-test
    scripts/check-spelling.sh

# CHANGES.md in the common form
check-changes:
    scripts/check-changes.sh --self-test
    scripts/check-changes.sh
