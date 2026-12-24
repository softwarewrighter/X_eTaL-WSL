# Asks

What this repository needs from the repositories it builds on and does
not have at the pins, and the bugs it finds in them. This repository
never changes them: each ask is filed here and taken to the repository
it is for; the code here uses the workaround named, and the workaround
goes when the ask lands at a pin (`XETAL_ML_COMMIT`,
`EXTENSIONS_COMMIT`).

Each entry: status (not yet taken, taken, landed, declined), kind
(feature, bug, speed), what needs it, why, a minimal example, and the
workaround meanwhile. Ids: X1, ... for X_eTaL; M1, ... for X_eTaL-ML;
L1, ... for X_eTaL-libraries; E1, ... for X_eTaL-extensions.

| # | Status | Kind | Ask | Needed by | Workaround |
| - | ------ | ---- | --- | --------- | ---------- |
| M1 | not yet taken | feature | X_eTaL-ML takes a network-as-a-value and seeded generated tasks as libraries of its own: X_eTaL-WSP's `libs/Model` and `libs/Tasks` (read at its HEAD, 2026-12-16) are the design this repository adapted; `libs/Mlp` and `libs/Tasks` here are local copies, recorded as this workaround. Every X_eTaL project that trains networks needs the same two things; WSP, WSL (and any later zoo consumer) would share one implementation | Sagas 1 to 7 (every step that trains or reads a network) | the local libraries, cited as adaptations in their docs |
| X1 | not yet taken; measured (rec/bench, 2026-12-17) | speed | X_eTaL Saga 22 (vector kernels; its ask M16): a kernel for `'+ '* i_nner` on Float matrices; this repository adds its numbers (training a zoo member) to the existing ask, not a new one. Measured on the Arch machine (beast48, Xeon E5-2680 v3): 280 to 350 ns a multiply-add, flat across shapes (64-square to 1024-square, and the zoo member's 1000x2x20, 1000x20x20, 1000x20x2); one 522-weight MLP's 100 epochs 144.2e6 multiply-adds in 42.3 s; a 2,000-member zoo 23.5 h of CPU | every training loop (Saga 1 step 5 on) | small networks, one process a core (plan L3); the zoo as made (rec/zoo/large) is 2 h 39 min at -j 48 |
| E1 | not yet taken; measured (rec/bench, 2026-12-17) | speed | X_eTaL-extensions Saga 20 (`tensors`): its kernels, and later a threaded matrix product, for training a weight autoencoder. The measured case for it: a Mini-Theta of 1M weights over 2,000 models is about 1e13 multiply-adds, 33 days at this machine's measured 300 ns a multiply-add; nothing interpreted closes that. What linalg already carries: a 512-square eigendecomposition and SVD in 1.48 s (Jacobi cannot finish 128-square in 600 s), so Sagas 4 and 6's factorizations are native already; the training loop is the remaining need | Saga 6 | Saga 5 decides with the user (plan L4) |
| E2 | not yet taken | feature | X_eTaL-extensions Saga 19's array files (XTLARR01, safetensors) readable from X_eTaL, for zoos past what text weights allow | Saga 5 | committed zoos kept small; large ones uncommitted text in `work/zoo/` |
| E3 | not yet taken | pin | X_eTaL-extensions moves `XETAL_COMMIT` to b43a5346 (2026-12-12, "bits") or later, so `xetal-x` -- the X_eTaL CLI at its pin -- reaches Bits (B34) as `bin/xetal` does (Byte, T12, is past both pins for now); then one program can use them with `la:` | TIES sign masks and packed weights beside `la:` (Saga 3 on) | programs run under `scripts/xtx` avoid Bits and Byte; hit in Saga 1 step 6: `NN`, `Mlp` and `Zoo` load `Random`, which uses `b_itXor`, so none of them loads under `xetal-x`; experiment 01 passes a table of features between the two interpreters instead (plan L5) |

## Offers

What this repository may build that belongs upstream once settled:

- A Hungarian (linear assignment) solver, if X_eTaL-libraries has
  none (Saga 2).
- The zoo manifest and generator, for any sibling that trains
  populations of small networks.
