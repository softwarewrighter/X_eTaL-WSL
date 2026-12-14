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
| X1 | not yet taken; to be measured (Saga 1 step 3) | speed | X_eTaL Saga 22 (vector kernels; its ask M16): a kernel for `'+ '* i_nner` on Float matrices; this repository adds its numbers (training a zoo member) to the existing ask, not a new one | every training loop (Saga 1 step 5 on) | small networks, one process a core (plan L3) |
| E1 | not yet taken; to be measured | speed | X_eTaL-extensions Saga 20 (`tensors`): its kernels, and later a threaded matrix product, for training a weight autoencoder | Saga 6 | Saga 5 decides with the user (plan L4) |
| E2 | not yet taken | feature | X_eTaL-extensions Saga 19's array files (XTLARR01, safetensors) readable from X_eTaL, for zoos past what text weights allow | Saga 5 | committed zoos kept small; large ones uncommitted text in `work/zoo/` |

## Offers

What this repository may build that belongs upstream once settled:

- A Hungarian (linear assignment) solver, if X_eTaL-libraries has
  none (Saga 2).
- The zoo manifest and generator, for any sibling that trains
  populations of small networks.
