Saga 1 step 4: mlp (docs/plan.md, L6, L9, L12). libs/Tasks and libs/Mlp, test-first.
- First read ../X_eTaL-WSP's libs/Model and libs/Tasks (design only, at its HEAD): if they suit, ask (docs/asks.md) that they move to X_eTaL-ML and use a local copy only as a recorded workaround; otherwise say why not.
- libs/Tasks: generated tasks a linear model does not solve (spirals, moons, XOR-like blobs, a few related variants for Saga 3's families), train / validation / test disjoint by seed; a linear baseline's accuracy recorded for each.
- libs/Mlp: an MLP as a value in X_eTaL-ML's NN layout (state the axis convention once in its docs); flatten to one weight vector and back (exact; Saga 2 to 4 work on the vector); forward with every layer's input, the multiply-adds counted; accuracy and per-example loss; train with X_eTaL-ML's Optim (gradient checked by finite differences in a test); save and load that round-trip exactly.
- A demo per library; the gate runs both in a few seconds.
Done when a member trained by a seed saves, loads and gives its recorded accuracy exactly, and the flat vector round-trips bit for bit.
