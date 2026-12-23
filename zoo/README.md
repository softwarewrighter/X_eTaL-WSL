# The model zoos

Populations of small trained networks, each member made from one line
of a tab-separated file (the columns are in
[`libs/Zoo/docs/README.md`](../libs/Zoo/docs/README.md)).

| File | What |
| ---- | ---- |
| `spec.xtl` | writes a zoo's spec, `NAME/spec.tsv`: a sweep of task family, noise, widths and learning rate, with the zoo split |
| `gen.xtl` | trains one member from its spec line |
| `fixture/` | 24 members (2-8-8-2, 50 epochs), committed whole: spec, manifest, summary, and each member's weights (`ID/member.txt`) and checkpoints (`ID/ckpt-25.txt`, `ID/ckpt-50.txt`) |
| `large/` | 2,000 members (four widths, 100 epochs): the spec only; the record is in `rec/zoo/large/`, the weights are made into `work/zoo/large/` |

```bash
just zoo fixture          # train every member not yet made, into work/zoo/fixture/
just zoo-verify fixture   # train it again from its manifest and compare
just check-zoo            # what the gate checks
```

`just zoo NAME` runs one process a core, skips finished members (an
interrupted run resumes), and makes again any whose spec line changed.
A change to the programs is not noticed: remove `work/zoo/NAME/`.

## Choices

- A member is trained in chunks of its checkpoint interval, and Adam's
  moments restart at each chunk: 100 epochs with checkpoints every 25
  is four runs of 25 from where the last stopped.
- Training is full batch, so there is no data order; the data seed
  column repeats the task seed.
- Multiply-adds count the training only: three forward passes a step.
- Wall time is measured while the machine is full, so it is the cost
  of a member in a zoo, not of one alone. It is the one column that
  differs when a zoo is made again.
- The commit, machine and pins that made a zoo are in its record's
  `run.log`, one entry a run, not repeated on every line.
