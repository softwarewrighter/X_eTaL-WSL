Saga 1 step 3: bench (docs/plan.md, "The speed budget", L2, L3, L10, L12). Measure, on macOS and on the Arch machine, what the plan's budget only estimates; replace the estimates with the numbers.
- X_eTaL's matrix product (`'+ '* i_nner`) at the shapes a zoo member uses and at 64, 256 and 1024 square; linalg's la:s_vdS and la:e_igVecs against Matrix's Jacobi at widths 16, 32, 128, 512 (does linalg remove WSP's W5 limit?); Bits and Byte operations if the pin has them.
- One small MLP (about 500 weights, a generated task, 1,000 examples) trained for 100 epochs with X_eTaL-ML's Optim: wall time, multiply-adds counted, peak memory (scripts/measure.sh).
- par.sh scaling: the same job N times at 1, 2, 4, ... all cores; throughput and memory, to see where memory bandwidth or NUMA bends it.
- Determinism: the same seed on macOS and Linux gives the same bytes (weights after training, printed in full); if not, where the first difference arises and what the zoo must do about it.
- Programs and logs committed under rec/bench/; the budget table in docs/plan.md replaced by measured rows (marked measured, with machine and commit); the zoo size for step 5 set from them.
- The numbers added to docs/asks.md X1 and E1 (X_eTaL Saga 22, X_eTaL-extensions Saga 20), as the existing asks' evidence; a new ask only if something is missing from both.
Done when every row of the budget is measured on both machines and step 5's zoo size and runtime follow from them.
