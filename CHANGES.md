# Changes

Every commit, newest first, grouped by day in Pacific time, as
committed. Each line begins with the commit's time and a category
(`14:05` then `feat`, as below).

Categories: `feat` new capability, `fix` a bug or wrong behavior,
`refactor` structure without behavior change, `test` tests only,
`build` build and tooling, `exp` experiments, `docs` documentation,
`design` a decision recorded, `plan` saga planning and reordering,
`chore` agentrail bookkeeping (step complete, saga archive).

## 2026-12-24

- 09:00 `exp` libs/Inspect and experiment 01 (Saga 1 step 6, its last). Inspect: the per-layer statistics of Unterthiner et al. and the L1 and L2 norms, distances between networks in weights (L2, cosine) and in function (disagreement, output distance on a probe set). Experiment 01 (conceptual): ridge on those statistics, fitted on train-zoo, chosen on validation-zoo, scored once on 300 unseen networks: R2 0.70 from the weights alone, against 0.00 from width and learning rate and 0.97 when told the task and its noise; reading costs 1.7 ms a network, running it 306 ms. Programs that use Linalg now run through xetal-x in the experiment scripts. docs/report.md begun; Saga 2's steps reviewed (it trains its own pairs); ask E3 has its first real case.

## 2026-12-23

- 00:11 `exp` the large zoo, recorded (rec/zoo/large/; Saga 1 step 5): 2,000 members trained on beast48 in 2 h 39 min at 48 processes, then made again from the manifest alone in 2 h 39 min, every hash the same. The earlier estimate (1 h 46 min) was low: its sample let the wide members run on a half-idle machine. Mean test accuracy 0.830; the task and its noise decide most of it, width and learning rate little, which sets the baseline step 6 must beat. The plan's budget table, README status and ask X1 carry the measured numbers.

## 2026-12-22

- 19:03 `design` production use recorded (the user's decision): Arch systems with large RAM, with and without GPUs; nothing here may require a GPU, and where there is one it is for the minimal backpropagation still needed (docs/plan.md, "The target machine"; CLAUDE.md).
- 19:00 `design` Linux only: macOS is not a target (the user's decision). The plan, README, CLAUDE.md and rec/bench/README.md no longer promise a macOS run or a macOS gate; the scripts' existing macOS branches are left in place, unused.
- 18:52 `feat` libs/Zoo and zoo/ (Saga 1 step 5, before the large run). A zoo is a tab-separated spec, one line a member; zoo/gen.xtl trains a member from its line, scripts/zoo.sh runs the missing ones through par.sh under measure.sh and writes the manifest (accuracy and loss on three splits, training multiply-adds, wall time, weight hash), summary and per-member cost; zoo-verify.sh makes a zoo again from its manifest alone and compares. The fixture (24 members with checkpoints) is committed and the gate trains it again, byte for byte, in about 15 s. scripts/test-zoo.sh is the end-to-end test, written first. zoo/large/spec.tsv: 2,000 members, estimated at 1 h 46 min on 48 threads from a 48-member sample (152 s a member with every thread busy; more than step 3 projected, the widths now reaching 32 and the training split 2,048). The Zoo demo's baseline re-blessed: a missing space in its output.
- 17:47 `feat` libs/Tasks and libs/Mlp (Saga 1 step 4). Tasks: X_eTaL-WSP's MINSTD position-addressed generator and split discipline adapted to the plan's three-way split (2048/512/1024, disjoint windows), plus the task shapes -- xor quadrants, two-arm spirals, two moons, WSP's clusters -- each parameterized by (seed, noise, shape) so Saga 3's families are variants of one generator; the demo records the linear baseline's accuracy (about 0.5: a line cannot solve them). Mlp: a ReLU MLP as a value in NN's layout (WSP's Model adapted), flatten to one vector and back (bit-exact; the unflatten window bug the finite-difference test caught, fixed), forward with every layer's input and the multiply-adds counted, per-example losses, accuracy, the backprop gradient (verified against central differences to 1e-8), full-batch Adam training through Optim, and the exact text save/load. A member trained from seed 5 reaches 0.996 on xor, saves, loads, and gives the same accuracy exactly. Ask M1 filed: the pair belongs in X_eTaL-ML.

## 2026-12-17

- 22:18 `exp` the speed budget, measured (rec/bench/): the matrix product at 280-350 ns a multiply-add on beast48 (flat across shapes), the 522-weight MLP's 100 epochs 144.2e6 multiply-adds in 42.3 s, the 2,000-member zoo 23.5 h of CPU -- 74 min at -j 48, 57 at -j 24 (par.sh linear to 16 processes, 16.5x at the 24 physical cores, 19.1x at 48: the bend is hyper-threading), linalg's 512-square eig+SVD in 1.48 s against Jacobi unfinished at 128-square in 600 s (WSP's W5 limit removed), Bits at 470 ns a word, and run-to-run determinism byte-identical (mlp-100.out holds every weight; the macOS run compares). Byte (T12) measured as absent: it lands in X_eTaL's steps 279-280, past the pin, correcting plan L5's note. scripts/bench.sh (per-machine records, resume, `just bench`), the plan's budget table replaced with measured rows, asks X1 and E1 carrying the numbers.
- 13:37 `docs` docs/papers.md, the specification: twelve papers read at source (arXiv full text; Theta's blog, paper and repositories), every id verified against the arXiv API; what each claims, what we take with equation and algorithm numbers, twenty-three choices of ours (P1 to P23) where a paper leaves a gap, the saga and class each serves. The research conversation's claims checked: all confirmed but one corrected (Theta has an arXiv paper, 2612.25075); Theta's code and checkpoints are MIT, its paper CC BY-NC-SA; the survey cites neither TIES nor task arithmetic. Nothing in Sagas 1 to 4 changes (docs/plan.md, Sources).

## 2026-12-16

- 19:33 `build` Saga 1 step 1, the scaffold: scripts adapted from X_eTaL-WSP (common, toolchain with the two pins, pin, libpath, xt, xtx, libs, experiments, new-*, run-*, regtest, test-*, doc-test, selftest, check-*) and new here: `scripts/par.sh` (L3: a job list on every core, one process a job, a result file a job) and `scripts/measure.sh` (L10: wall, CPU, peak memory, energy); templates, justfile, the gate. Pins (L5): XETAL_ML_COMMIT c59b738 (X_eTaL b43a534, which has Bits B34 and Byte T12) and EXTENSIONS_COMMIT 873deda (X_eTaL c8b09e7, which has neither): the disagreement recorded in docs/plan.md, the ask as E3 in docs/asks.md. The gate is green on the Arch machine (48 threads); the macOS run is the next session's first item.

## 2026-12-13

- 17:08 `plan` docs/plan.md: weight-space learning on a many-core, no-GPU machine; decisions L1 to L13 (libraries, macros and extensions before any language change; parallel by processes; a native tier only after measurement and the user's yes); nine sagas; agentrail saga 1 (foundations), six steps. README, CLAUDE.md (AGENTS.md its symlink), LICENSE, COPYRIGHT, docs/asks.md, docs/research.pdf and its text.
