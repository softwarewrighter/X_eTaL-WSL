Saga 1 step 5: zoo (docs/plan.md, L3, L8, L9, L10). libs/Zoo and zoo/, test-first.
- The manifest (L8): one line a member (task, widths, init seed, data-order seed, optimizer, learning rate, epochs, checkpoint epochs), and after training its accuracies and losses per split, its multiply-adds, wall time, and a content hash of its weights. A member is made from its line alone; the train-zoo / validation-zoo / test-zoo split (L9) is part of the manifest.
- zoo/gen.xtl (one member, from a manifest line) and a recipe (`just zoo NAME`) that runs every missing member through scripts/par.sh into work/zoo/NAME/.
- A fixture zoo (tens of members, a few factors varied, checkpoints included) committed and checked by the gate: regenerated members hash the same.
- The large zoo (about 2,000 members, or the size step 3 set) generated offline on the Arch machine; its manifest, hashes, log and summary committed under rec/zoo/; the gate checks the record is complete and its summary follows from it.
Done when the large zoo regenerates from its manifest with the same hashes, and its record is committed.
