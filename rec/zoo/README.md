# Offline zoo runs

One directory a zoo, filed by `scripts/zoo-record.sh`; the gate checks
that each is complete (`scripts/check-zoo.sh`). The specs are in
[`zoo/`](../../zoo/README.md); the weights are not committed.

| File | What |
| ---- | ---- |
| `manifest.tsv` | one line a member: its spec, then what training gave (columns in [`libs/Zoo/docs/README.md`](../../libs/Zoo/docs/README.md)) |
| `summary.tsv` | counts and means, computed from the manifest |
| `cost.tsv` | each member's wall and CPU seconds and peak memory |
| `run.log` | the machine, commit, pins and times of the run |
| `again.tsv`, `again.log` | the second run, made from the manifest alone: each member's hash, and its log |

## large

2,000 members on beast48 (48 processes on 24 cores), 2026-12-22.

| | First run | Second run |
| - | --------- | ---------- |
| wall | 2 h 39 min | 2 h 39 min |
| members with the same hash | - | 2,000 of 2,000 |

The second run agrees in every column but the wall time. The first
took 124 hours of CPU time for 6.2e11 training multiply-adds, at most
25 MB of memory a member; the weights and checkpoints are 167 MB on
disk. Energy was not readable.

| Widths | Members | Seconds a member | Mean test accuracy |
| ------ | ------- | ---------------- | ------------------ |
| 2-8-8-2 | 504 | 47 | 0.820 |
| 2-16-16-2 | 504 | 145 | 0.833 |
| 2-20-20-2 | 500 | 215 | 0.834 |
| 2-32-32-2 | 492 | 503 | 0.832 |

Seconds are with every hardware thread busy.

| Noise | Mean test accuracy |
| ----- | ------------------ |
| 0.0 | 0.979 |
| 0.1 | 0.862 |
| 0.2 | 0.769 |
| 0.3 | 0.709 |

By task: xor 0.887, moons 0.887, spiral 0.716. The task and its noise
move accuracy far more than width or learning rate (0.822 to 0.834)
do, so a predictor of accuracy from weights has to be compared with
one that is told the task, the noise and the other settings.
