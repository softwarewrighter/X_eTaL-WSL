# The speed budget, measured

What `docs/plan.md`'s table only estimated, measured by
`scripts/bench.sh` (L2, L3, L10, L12 of the plan). The programs are
the `.xtl` files beside this README; the records are one directory a
machine (`beast48/` here), each measurement a `<label>.tsv` (metrics),
`.out` (the program's output), `.err`, `.time` (GNU time's report),
and `summary.tsv` rebuilt from them. `mlp-100.out` holds every
trained weight in full: the determinism record, to which the macOS
run must be byte identical. Rerun everything with
`BENCH_FORCE=1 scripts/bench.sh`; a recorded measurement is skipped
otherwise. On a new machine, one run of `just bench` writes its own
directory; nothing of another machine's is touched.

Machine: beast48, Arch Linux, 2 x Xeon E5-2680 v3 (24 cores, 48
threads), 251 GB RAM, no GPU. X_eTaL b43a5346 (bin/xetal) and
X_eTaL-extensions 873deda, its X_eTaL c8b09e7a (bin/xetal-x), at
commits 33d3272..ded6e99 of this repository, 2026-12-17. Energy
unreadable (RAPL root only): every row records `unavailable`.

## The matrix product, '+ '* i_nner

| Shapes (M K N) | Reps | Multiply-adds | Wall | ns a multiply-add |
| ------------- | ---- | ------------- | ---- | ----------------- |
| 1000 2 20 (a zoo member's first layer) | 500 | 20,000,000 | 7.06 s | 353 |
| 1000 20 20 (its second) | 20 | 8,000,000 | 2.37 s | 296 |
| 1000 20 2 (its last) | 500 | 20,000,000 | 5.93 s | 297 |
| 64 64 64 | 200 | 52,428,800 | 14.95 s | 285 |
| 256 256 256 | 5 | 83,886,080 | 23.38 s | 279 |
| 1024 1024 1024 | 1 | 1,073,741,824 | 354.16 s | 330 (141 MB) |

About 280 to 350 ns a multiply-add, flat across shapes (the 1024 case
pays 141 MB of peak memory). The plan's estimate of 85 to 166 ns came
from other machines; this Xeon is about twice that slow, and the
budget below is measured, not scaled.

## One small MLP, trained with Optim

`mlp.xtl`: 2 inputs, two tanh layers of 20, softmax over 2, 522
weights, 1,000 quadrant (XOR) points by seeded Philox, 100 full-batch
Adam steps (lr 0.01). 144,200,000 multiply-adds in 42.32 s (293 ns a
multiply-add, as the product rows predict), 11 MB of peak memory,
final loss 0.0434, accuracy 993 of 1000. Run twice: the outputs are
byte identical (the same seeds, the same order of operations; the
weights are in `mlp-100.out`).

## The zoo such members make (Saga 1 step 5's size)

2,000 members of this size are 84,600 s of CPU. At par.sh's measured
widths (below) that is about 74 min wall at -j 48, about 57 min at
-j 24: the zoo of 2,000 the plan names stands, an offline run of
about an hour, regenerable from its manifest.

## par.sh scaling: where the machine bends

48 jobs (the 128-square product, 3 reps, 6.3M multiply-adds, 1.88 s
a job) at every width:

| -j | Wall | Jobs a second | Times one process |
| -- | ---- | ------------- | ----------------- |
| 1 | 90.21 s | 0.53 | 1.0 |
| 2 | 45.64 s | 1.05 | 2.0 |
| 4 | 24.00 s | 2.00 | 3.8 |
| 8 | 12.43 s | 3.86 | 7.3 |
| 16 | 6.44 s | 7.45 | 14.0 |
| 24 | 5.48 s | 8.76 | 16.5 |
| 48 | 4.74 s | 10.13 | 19.1 |

Linear to about 16 processes; the useful width is the 24 physical
cores (16.5x), and hyper-threading's 48 threads add only a sixth
more (19.1x). A job's peak memory is about 8 MB, so memory is no
constraint at any width; the bend is hyper-threading, not bandwidth
or NUMA. A zoo at -j 24 is the sweet spot; -j 48 costs a little more
wall for a sixth more throughput.

## linalg against Matrix's Jacobi (does it remove WSP's W5 limit?)

The same deterministic symmetric matrix, eigendecomposition and SVD
(`la:e_ig` with `la:e_igVecs`, `la:s_vdS`) through xetal-x against
Matrix's cyclic Jacobi (`mx:e_igenvectors`) through xetal:

| N | linalg (eig + vecs + svd) | Matrix's Jacobi |
| - | ------------------------- | --------------- |
| 16 | 0.09 s | 2.48 s |
| 32 | 0.10 s | 71.32 s |
| 128 | 0.15 s | did not finish in 600 s |
| 512 | 1.48 s (177 MB) | did not finish in 600 s (90 MB) |

The eigenvalues agree where both finish: the largest absolute
difference is 1.1e-13 at 16, 8.0e-13 at 32 (cross-16/32 records).
Yes: linalg removes the limit entirely -- a 512-square
eigendecomposition and SVD in 1.5 s, where the pure-X_eTaL Jacobi
cannot finish a 128-square one in ten minutes. Sagas 4 and 6 use
`la:`; nothing waits on Matrix's Jacobi again.

## Bits (B34) at this pin

40 bitwise passes (xor, and, or, shift) over 32,000-word Int arrays
with a reduction a pass: 0.60 s, about 470 ns a word (the ask X24's
own measure, 0.02 s for ten xors of 32,000 words, was another
machine's). Byte (T12) is not at this pin: it lands in X_eTaL's
steps 279-280, just past b43a5346, so nothing of it could be measured
(plan L5's recorded note says the same).

## Determinism (L12)

Run to run on this machine: identical bytes, verified by cmp for the
full trained weights. `floats.out` prints the primitives (exp, log,
powers, division, a fixed-order summation, pi) at full precision; the
macOS run compares against `beast48/floats.out` and
`beast48/mlp-100.out` line by line -- the first differing line names
the primitive that diverges, if any does. That comparison is the
macOS half of this step, the first thing its run does.
