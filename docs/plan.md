# X_eTaL-WSL -- Implementation Plan

Weight-Space Learning (WSL) in X_eTaL: treating the weights of many
trained networks as data, to understand them (statistics, symmetry,
alignment), to combine them (interpolation, task arithmetic, merging),
to share them (a common base plus small coefficients over a learned
basis), and later to represent and generate them (embeddings, a small
weight autoencoder, nowcasting); on CPUs only, and measuring what each
costs and whether it beats training.

| Repo | Answers |
| ---- | ------- |
| X_eTaL | what the language is |
| X_eTaL-ML | how networks are written and trained in it |
| X_eTaL-extensions | native code behind X_eTaL functions (linalg now, tensors planned) |
| X_eTaL-fine-tuning | how one trained network is adapted, as lessons (LoRA, shared-basis adapters, forward-only optimization) |
| X_eTaL-WSP | whether a fixed program can diagnose, repair and verify one network's weights by closed-form edits |
| X_eTaL-manifolds | the geometry of representations and parameter spaces |
| X_eTaL-RSI | improving the procedure that improves |
| **X_eTaL-WSL** | **what can be learned from a population of trained networks, and whether reusing weights is cheaper than training them** |

Sources: `docs/research.pdf` (text in `docs/research.txt`), a design
conversation, archival and NOT normative. Its claims about papers and
their numbers (Theta's 76.3 / 60.4 / 67.4 percent, the survey's arXiv
id, every link) are the conversation's, unverified: each paper is read
at source (Saga 1 step 2) before anything is built on it, and the
paper then governs. That reading happened 2026-12-16/17: `docs/papers.md`
is the specification, every id verified against arXiv and every claim
of the conversation marked there (all confirmed except one corrected:
Theta has an arXiv paper, 2612.25075). Nothing in Sagas 1 to 4
changed; the notes for later sagas (Theta's tokenization for Saga 6,
P15 and P21; Saga 7's nowcaster starting with linear extrapolation,
P20) are in `docs/papers.md`. Its second half (a continuous-learning coding
model, inference gateway, experience store, X_eTaL-continual) is out
of scope here; what this repository contributes to it is named under
"Toward the larger goal" below.

## The target machine

The repository runs on Linux only, on an **Arch Linux server with many
fast cores, a lot of RAM and no GPU**; macOS is not a target (the
user, 2026-12-22), and a saga closes on the gate green there.

Production use (the user, 2026-12-22) is on Arch systems with large
system RAM, some with a GPU and some without. Weight-space work runs on
the CPU and in RAM everywhere; where there is a GPU it serves only the
little backpropagation that is still needed. So nothing here may
require a GPU, the gate included, and a method is preferred for how
little backpropagation it needs. A GPU path is not designed yet: it
would be an optional native tier, under L4 (a measurement, then the
user's yes).

What the CPU machine is good at, and so what this plan leans on:

- **Many independent processes.** Interpreted X_eTaL is single
  threaded, so a core is used by giving it its own program: one zoo
  member, one seed, one pair of models, one coefficient vector. A
  population of small networks is the natural workload (research,
  section 7: "thousands of independent small training jobs").
- **RAM.** A whole zoo's weights, every delta and every Gram matrix fit
  in memory at once; a factorization over thousands of models is a
  RAM problem, not a GPU problem.
- **Forward passes, not backward ones.** Evaluating a candidate
  (merged, interpolated, decoded, coefficient-searched) is a forward
  pass and parallelizes perfectly; searches over few numbers
  (merge coefficients, basis coefficients) are done by evaluating many
  candidates side by side.

## The speed budget (measured, Saga 1 step 3)

Measured on the Arch machine (beast48: 2 x Xeon E5-2680 v3, 24 cores,
48 threads, 251 GB RAM; X_eTaL b43a5346, xetal-x 873deda) at
repository commits 33d3272..ded6e99, 2026-12-17. The records are
`rec/bench/` (programs, logs, the summary; `just bench` reruns): the
matrix product `'+ '* i_nner` runs at **280 to 350 ns a multiply-add**
here (flat across shapes; 1024-square costs 141 MB), the MLP below at
293.

| Job | Multiply-adds | One core (measured) | 48 threads (measured) |
| --- | ------------- | ------------------- | ---------------------- |
| train a 500-weight MLP, 1,000 examples, 100 epochs (522 weights in truth: 2-20-20-2, full-batch Adam) | 1.44e8 | 42.3 s (11 MB) | - |
| a zoo of 2,000 such models | 2.9e11 | 23.5 h | 74 min at -j 48 (19.1x; 57 min at -j 24, the physical cores' sweet spot) |
| the zoo of 2,000 as made (`rec/zoo/large`: widths 8 to 32, 2,048 examples) | 6.2e11 | - | 2 h 39 min at -j 48 (124 h of CPU time) |
| align one pair (Hungarian on 32 units) and a 21-point interpolation | about 1e7 | about 3 s (at the measured rate) | - |
| eigendecompose and SVD a 512-square symmetric matrix through `la:` | - | 1.48 s | - |
| the same by Matrix's cyclic Jacobi | - | 128-square: over 600 s (unfinished); 512-square: over 600 s | - |
| a Mini-Theta autoencoder of 1M weights, 1 epoch over 2,000 models | about 1e13 | 33 days at the measured rate | needs native kernels (E1) |

Bits (B34): about 470 ns a word an operation (xor, and, or, shift
over 32,000-word arrays). linalg removes X_eTaL-WSP's W5 limit
outright: the 512-square row above (its eigenvalues match Jacobi to
8e-13 where Jacobi finishes). par.sh scales linearly to 16 processes,
reaches 16.5x at the 24 physical cores and 19.1x at 48 threads: a
job's 8 MB makes memory no constraint, and the bend is
hyper-threading, not bandwidth. Elementwise arithmetic (28 to 50 ns
an item on other machines) is not measured here; the MLP row is what
the sagas stand on. So Sagas 1 to 4 fit interpreted X_eTaL with
process parallelism, and learned representations (Saga 6) do not
without native kernels (L4). The zoo of 2,000 stands: 2 h 39 min
offline as made in step 5 (wider members and more examples than the
row above it assumed), and made again from its manifest with every
hash the same.

## Decisions

**L1. X_eTaL for the algorithms; bash for scripts.** Every
weight-space algorithm (statistics, permutation, alignment,
interpolation, task arithmetic, merging, dictionaries) is an X_eTaL
library or experiment, readable as the mathematics. Scripts are bash
for Linux (bash 5, GNU tools), plus awk; `just` is
the entry point. No Python in the gate or in any required path (as in
X_eTaL-WSP's W1). Proposed, for the user to confirm: Python only for
the optional Theta reference run (Saga 8), isolated under
`reference/`, via `uv venv` and `uv pip install`, never required.

**L2. Libraries, macros, extensions: in that order; no new language
primitives** (research, section 6: none "until an experiment
establishes a genuine need"). The user asked (2026-12-13) whether
non-GPU WSL can be done this way and whether more language extensions
or speed work is warranted. The answer this plan works to:

| Need | Where it is met | Status |
| ---- | --------------- | ------ |
| weight statistics, permutations, interpolation, task vectors, TIES, soups, Hungarian matching | X_eTaL libraries here (`libs/`) | write |
| networks, training, optimizers, LoRA, attention | X_eTaL-ML at the pin | exists |
| SVD, symmetric eigen, least squares, solves (shared bases, PCA of deltas, Gram matrices) | X_eTaL-extensions `linalg` (`la:`, nalgebra) | exists; replaces WSP's slow Jacobi (W5) |
| quantized and packed weights, sign masks (TIES), bit-flip faults, content hashes | X_eTaL's Bits (B34) and Byte (T12, 2026-12-12/13) | Bits exists at the ML pin (b43a5346); Byte (T12) and the file byte I/O (RX1) land just past it, so a pin move brings them; the extensions' pin has neither (ask E3) |
| zoo files: weights at scale, not text | X_eTaL-extensions' array files (XTLARR01, safetensors; its Saga 19) | planned there: ask |
| a fast dense matrix product | X_eTaL Saga 22 (vector kernels, ask M16) and X_eTaL-extensions Saga 20 (`tensors`, `tn:`, matrixmultiply, resident arrays) | planned there: ask, measured here |
| threads inside one process | `tensors` kernels using several cores (matrixmultiply's threading) | not planned: ask, only if Saga 5 measures the need |
| macros | only where a pattern repeats across libraries (a layer-wise map over a network's matrices is the likely one) | when earned |

Justified now: speed, not language. The language already has what WSL
needs (arrays, tuples, Byte, Bits, extensions); the cost is the matrix
product, which two sibling sagas already plan. This repository adds
its measurements to those asks (Saga 1 step 3) rather than new ones.
A new primitive is asked for only with a program here that needs it
and a measurement.

**L3. Parallel by processes.** `scripts/par.sh` runs a list of
deterministic jobs (`xargs -P`, `nproc`), each writing one result file named by its seed and
parameters; a job is rerun only if its result is missing or its inputs
changed. No threads, no scheduler, no cluster: one machine first; the
same jobs run on several later by splitting the list.

**L4. A native CPU tier only after a measurement, and with the user's
yes** (as X_eTaL-WSP's W2 and X_eTaL-RET's Tier B). First choice: the
sibling extensions (`linalg` now, `tensors` when it lands). Last
resort: a Rust crate here (rayon, pure-Rust kernels, no system BLAS),
checked against the X_eTaL reference on small cases within a stated
tolerance. Saga 5 decides with the numbers.

**L5. Pins.** `XETAL_ML_COMMIT` (X_eTaL-ML, and through it the X_eTaL
and X_eTaL-libraries it pins), and `EXTENSIONS_COMMIT` (X_eTaL-extensions,
for `xetal-x` and `linalg`). Step 1 checks the two agree on X_eTaL's
commit, or records which wins and why. Moved only at a saga start or
when an ask lands, in their own commit after the gate.

Recorded at Saga 1 step 1 (2026-12-16): they disagree.
`XETAL_ML_COMMIT` c59b738 pins X_eTaL b43a5346 (2026-12-12, "bits"),
which has Bits (B34, on Int); `EXTENSIONS_COMMIT` 873dedaa
pins X_eTaL c8b09e7a (2026-12-11), which has neither. Measured at
step 3 (2026-12-17): Byte (T12) is not at either pin either -- it
lands in X_eTaL's steps 279-280, after b43a5346 -- so the file byte
I/O (RX1) and Byte arrays wait for a pin move. X_eTaL-ML's pin
wins: `bin/xetal` is built from it, so Bits is in the interpreter
this repository's own libraries run under; `xetal-x` is
the X_eTaL CLI at the extensions' pin with the native extensions
behind it, so a program run through `scripts/xtx` speaks that earlier
era of the language. The ask that reconciles them is E3 in
`docs/asks.md` (extensions moves its pin to b43a5346 or later); until
it lands, no program may use Bits together with `la:`, and none does.

**L6. Reuse before writing; never edit a sibling.** Needs go in
`docs/asks.md` with the workaround used meanwhile. X_eTaL-WSP's
`libs/Model` and `libs/Tasks` are read for their design (an MLP as a
value, seeded disjoint splits); if they suit, ask that they move to
X_eTaL-ML rather than copying them.

**L7. Boundaries with the siblings.**

| Topic | Here | There |
| ----- | ---- | ----- |
| shared bases | learned from a population of trained deltas (PCA, SVD, dictionaries over a zoo) | X_eTaL-fine-tuning Saga 3: an adapter trained by gradient in a fixed shared basis, as a lesson |
| merging | weight-space merges (soups, task arithmetic, TIES, aligned averaging), no data or validation only | X_eTaL-WSP Saga 2: the ridge merge of teachers (O4, Eq. 5), closed form with data |
| forward-only optimization | used to search few coefficients (merge weights, basis coefficients) | X_eTaL-fine-tuning: MeZO and its kin as optimizers of full weights |
| repair | learned repair from a zoo (Saga 7) | X_eTaL-WSP: programmed repair |
| geometry | loss barriers and paths as measurements | X_eTaL-manifolds: the geometry itself |

**L8. The model zoo is data.** Each member: task, architecture, width,
seeds (init, data order), optimizer, epochs, checkpoints at fixed
epochs, accuracy and loss on each split, a content hash of its
weights, and the program and commit that made it, in a manifest (one
line a member). A small zoo (tens of members) is committed as a
fixture and runs in the gate; large zoos are generated offline into
`work/zoo/` (never committed), and their manifests, hashes, logs and
summaries are committed under `rec/`. A zoo can be regenerated bit for
bit from its manifest.

**L9. Splits, twice.** Data: train, validation, test, disjoint by
seed; no method reads test, only a report does. Models: a zoo is split
by member into train-zoo, validation-zoo and test-zoo, so anything
learned from weights (an accuracy predictor, a basis, an encoder) is
judged on networks it has not seen (research: "generalization ...
detect overfitting to the model zoo").

**L10. Count the cost** (research, "Benchmarking requirements").
Every experiment records accuracy before and after, retention of what
was not targeted, multiply-adds (counted by the program), wall time,
CPU time and peak memory (`scripts/measure.sh`: GNU `time -v`,
package `time`), storage in bytes, and energy
where the machine exposes it (Intel RAPL under
`/sys/class/powercap`, often root only; recorded as unavailable
otherwise). A weight-space method is compared with training at equal
cost, and the comparison says which side it favors.

**L11. Say what kind of result it is.** Every experiment's README has
a `Class:` line: exact (the paper's model, data and evaluation),
numerical (a property or theorem checked), conceptual (the paper's
question on our small models), extension (a question the paper does
not ask), negative (tried, did not hold). A small-model result is
never presented as a paper's.

**L12. Deterministic, test first.** Programs take `--seed`; the same
seed gives the same bytes run to run (checked in Saga 1 steps 3 and
5; a difference in the last bits of a Float is recorded, not hidden).
Red, Green, Refactor; reg-rs baselines committed, blessed only after
reading the diff.

**L13. Pages later, in Rust/Yew/WASM** as the siblings do (Saga 9);
the research's "Weight Space Explorer" (permutation, interpolation, the
atlas) is their first content.

## Layout

```
libs/          Tasks Mlp Zoo Inspect Align Merge Share (planned names, settled per step)
experiments/   NN-slug/: X_eTaL programs, reg/ baselines, rec/ recorded runs, README
zoo/           generator programs and manifests of the committed fixtures
rec/           records of offline runs (manifests, hashes, logs, summaries)
work/          pinned clones, built binaries, large zoos (never committed)
docs/          plan.md papers.md asks.md report.md research.pdf research.txt
scripts/       bash: toolchain, pins, gate, par.sh, measure.sh, new-lib, new-exp
templates/     Library, Experiment
reference/     optional, Saga 8 only: the Theta reference run (Python via uv)
```

## Sagas

One agentrail saga is active at a time; finished ones are archived.
Each step: a failing test first, the gate, docs, a commit with
`.agentrail/`, `agentrail complete`. A saga's steps are confirmed when
it starts, from what the last one found; only Saga 1 is entered in
agentrail now.

### Saga 1 -- foundations  [DONE]

A small zoo of trained networks, generated in parallel and
reproducibly, and the first question asked of it.

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | scaffold | CLAUDE.md rules and commands, pins (L5), scripts (adapted from X_eTaL-WSP, bash only), `par.sh`, `measure.sh`, justfile, gate, templates, README, CHANGES.md, docs/asks.md; green on Arch |
| 2 | papers | `docs/papers.md`: each paper read at source, what it claims, what we take, its equations, the gaps and our choices; the research's claims checked |
| 3 | bench | X_eTaL's speed for this work on the Arch machine: the matrix product, one MLP's training, `par.sh` scaling from 1 core to all, memory a process, run-to-run bit equality; the budget table above replaced by measurements; findings added to the asks for X_eTaL Saga 22 and X_eTaL-extensions Saga 20 |
| 4 | mlp | `libs/Tasks` (generated tasks a linear model does not solve, splits by seed) and `libs/Mlp` (an MLP as a value, flatten and unflatten to one weight vector, forward with each layer's input, accuracy, loss, train with X_eTaL-ML's Optim, save and load exact) |
| 5 | zoo | `libs/Zoo` and `zoo/`: the manifest (L8), a member from its line, the fixture zoo committed, a 2,000-member zoo generated offline on the Arch machine with `par.sh` and recorded |
| 6 | inspect | `libs/Inspect` (per-layer statistics, weight distances, functional distance on a probe set); experiment 01: predict a member's test accuracy from its weight statistics, ridge on train-zoo, scored on test-zoo, against the mean and a hyperparameter-only baseline (after Unterthiner et al., 2020); the saga's report |

Done when the 2,000-member zoo regenerates from its manifest on the
Arch machine, its record is committed, and experiment 01 says, on
unseen networks, how much of accuracy the weights alone reveal.

What it found is in `docs/report.md`: R2 0.70 from the weights alone
(experiment 01).

### Saga 2 -- symmetry and alignment

Steps as reviewed at the end of Saga 1. Changed: step 3 trains its own
pairs, since no two members of the large zoo share a task seed;
step 4's canonical form also fixes the rescaling.

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | permute | `libs/Align`: permuting hidden units, and ReLU's positive rescaling, leave the function unchanged (property tests) |
| 2 | match | weight matching and activation matching (Git Re-Basin), a linear assignment solver (Hungarian) in X_eTaL, checked against brute force on small widths |
| 3 | interpolate | a zoo of pairs (one task, two init seeds; noise 0.0 and 0.1, widths 8 to 32, several training lengths), then experiment 02: loss and accuracy along the line between the two, raw and aligned; the barrier against width and training length (linear mode connectivity, Entezari et al.) |
| 4 | canonical | a cheap canonical form (units rescaled to one norm, then sorted) against matching: how much of the barrier each removes, and what it costs |
| 5 | report | what alignment buys, per width |

### Saga 3 -- arithmetic and merging

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | family | a base model and specialists fine-tuned from it on related tasks; a few trained from scratch as controls |
| 2 | task-vectors | addition, negation (forgetting a task), scaling; retention of the others measured |
| 3 | merge | uniform and greedy soups, TIES (trim, elect sign by Bits masks, disjoint mean), aligned averaging of independently trained members (Saga 2) |
| 4 | search | merge coefficients searched on validation by many forward passes side by side (`par.sh`), against fine-tuning from the base at equal multiply-adds |
| 5 | report | when merging beats training, at what cost |

### Saga 4 -- shared weight dictionaries

The research's original question: do specialists' deltas share
structure, `dW_i ~ sum_j c_ij B_j`?

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | deltas | tens to hundreds of specialists from one base (Saga 3's family, larger); the deltas as one matrix |
| 2 | basis | `libs/Share`: a shared basis by PCA of the deltas (Gram matrix and `la:` eigen; per layer and whole network); reconstruction error, functional error and accuracy against k; held-out specialists (L9) |
| 3 | new-task | a new specialist by its k coefficients alone: closed form (least squares on a layer's outputs), and searched forward-only across cores; against full fine-tuning and LoRA at equal cost; storage counted |
| 4 | interference | sparse dictionaries and per-layer bases; when sharing makes tasks interfere |
| 5 | report | storage, cost and accuracy of sharing; a hand-off note to X_eTaL-fine-tuning Saga 3 |

### Saga 5 -- native decision

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | speed-plan | with the user: the measured costs of Sagas 1 to 4; what has landed of X_eTaL Saga 22 and X_eTaL-extensions Saga 20; whether Saga 6 needs a Rust tier here (L4); the zoo's binary format |
| 2+ | (from step 1) | for example: zoo files in XTLARR01 or safetensors; a 20,000-member zoo; a threaded kernel with parity tests against X_eTaL |

### Saga 6 -- learned representations

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | tokens | weights as tokens: a neuron's incoming row with its layer and position (SANE); padding and masks for mixed widths |
| 2 | baselines | embeddings without learning: statistics (Saga 1), PCA of flattened and of canonicalized weights |
| 3 | autoencoder | a small weight autoencoder (MLP, then attention from X_eTaL-ML) on train-zoo; reconstruction and functional fidelity on test-zoo; properties predicted from the embedding |
| 4 | atlas | nearest neighbors and a 2-D map of the zoo by embedding |
| 5 | generate | sampling the latent space and decoding; how many decoded networks work |
| 6 | latent-opt | refining a decoded network in latent space against in weight space, at equal cost (the research's "2.8 times fewer steps" is the claim to test, with wall time) |

### Saga 7 -- trajectories and repair

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | nowcast | predicting later checkpoints from earlier ones: linear extrapolation, then a small learned predictor (NiNo, simplified); steps and wall time saved |
| 2 | learned-repair | corrupted members restored through the autoencoder, against X_eTaL-WSP's programmed repair on the same faults |

### Saga 8 -- Theta reference (optional; needs L1's Python decision)

Theta-200M run on CPU on the Arch machine from its official code, on a
few small public networks; what it reconstructs and how fast, beside
our Mini-Theta. Only if the user confirms L1's exception.

### Saga 9 -- pages

The Weight Space Explorer: permutation and alignment, interpolation
raw and aligned, task arithmetic, the zoo atlas; X_eTaL in the
browser on fixture-sized models.

## Toward the larger goal

The research's second half wants a CPU-first, continuously improving
coding model. What this repository can contribute, once its small
results hold: whether merging and shared bases beat training per
multiply-add on CPUs (Sagas 3 and 4); coefficient search as a
forward-only, embarrassingly parallel workload (Saga 4); and the
zoo-and-manifest discipline for versioned, reversible weight changes.
Moving to real coding models is a later decision with the user,
after Saga 5, and probably another repository (the research's
X_eTaL-continual).

## Traps already seen

- **Interpreted speed.** About 100 ns a multiply-add: a design that
  needs one big model trained is the wrong design here; a design that
  needs many small ones trained independently is the right one.
- **A Hungarian solver is cubic.** Fine to width 64; past that, a
  greedy or auction method, measured against it.
- **Text weights do not scale.** Committed fixtures stay small; large
  zoos wait for a binary format (Saga 5) or stay uncommitted.
- **Floats across machines.** A summation order differing between
  builds changes the last bits; seeds then give different zoos. Saga 1
  step 3 checks it before any record depends on it.
- **The pins may disagree.** X_eTaL-ML and X_eTaL-extensions each pin
  their own X_eTaL; Bits and Byte (2026-12-12/13) are only at the newest.
- **Choosing on validation inflates validation** (L9): merge
  coefficients and basis sizes are reported on test only once.
