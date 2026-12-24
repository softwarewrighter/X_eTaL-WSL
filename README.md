# X_eTaL-WSL

Weight-space learning in
[X_eTaL](https://github.com/softwarewrighter/X_eTaL), the eXperimental
Extensible Typed Array Language: the weights of many trained neural
networks treated as data, to understand, align, merge, share and
eventually generate them, on ordinary CPUs.

## Introduction

A trained network's weights are usually an opaque blob that only its
own forward pass reads. *Weight-space learning* reads them instead:
train hundreds or thousands of small networks, and ask what their
weights have in common. Two networks that compute the same function
can look different only because their hidden units are in another
order; aligned, they can often be averaged. Specialists fine-tuned
from one base differ by deltas that may share a few directions, so a
new specialist might be a handful of coefficients rather than a whole
model. And a learned encoder of weights can map a whole population of
networks, predict how good one is without running it, or decode new
ones.

Every step here is an operation on whole arrays -- a permutation, a
distance, an average, a projection, a factorization -- which makes it
a natural subject for an array language.

## Summary

| Track | Question | How |
| ----- | -------- | --- |
| zoo | what does a population of trained networks look like? | many small networks trained in parallel, one process a core, recorded and regenerable |
| inspect | what do the weights alone reveal? | statistics of each layer, used to predict accuracy on unseen networks |
| align | are two networks the same up to symmetry? | permuting hidden units to match (Git Re-Basin), then interpolating |
| merge | can trained networks be combined without training? | task arithmetic, model soups, TIES-merging |
| share | do specialists share structure? | a basis learned from their deltas; a new specialist as k coefficients |
| represent | can weights be encoded and decoded? | a small weight autoencoder (after SANE and Theta), later |

The networks are small (hundreds to tens of thousands of weights),
so results here test the methods and repeat the papers' questions at
small scale; they do not reproduce results on large models. Each cost
is measured against simply training, on CPU only.

How this fits with the repositories it builds on:

| Repository | What |
| ---------- | ---- |
| [X_eTaL](https://github.com/softwarewrighter/X_eTaL) | the language |
| [X_eTaL-libraries](https://github.com/softwarewrighter/X_eTaL-libraries) | matrices, statistics, random numbers, tests |
| [X_eTaL-ML](https://github.com/softwarewrighter/X_eTaL-ML) | neural networks and their training |
| [X_eTaL-extensions](https://github.com/softwarewrighter/X_eTaL-extensions) | native linear algebra and, later, fast kernels |
| [X_eTaL-fine-tuning](https://github.com/softwarewrighter/X_eTaL-fine-tuning) | lessons in adapting one trained network |
| [X_eTaL-WSP](https://github.com/softwarewrighter/X_eTaL-WSP) | diagnosing and repairing one network's weights |
| **X_eTaL-WSL** (this repository) | learning from many networks' weights |

## Status

**Saga 1 (foundations) is done; Saga 2 (alignment) is next.** A zoo of
2,000 small networks was trained and remade exactly
([`rec/zoo/`](rec/zoo/README.md)), and from the statistics of an unseen
network's weights alone its accuracy is predicted with R2 0.70
([experiment 01](experiments/01-accuracy-from-weights/README.md)).
Results are in [`docs/report.md`](docs/report.md). The plan is
[`docs/plan.md`](docs/plan.md).

| Part | What | State |
| ---- | ---- | ----- |
| foundations | toolchain, parallel jobs, measurement, model zoo, weight statistics | done |
| alignment | symmetry, matching, interpolation | planned |
| merging | task arithmetic, soups, TIES | planned |
| sharing | shared bases over specialists' deltas | planned |
| representations | weight autoencoder, atlas, generation | planned |
| pages | live demos in the browser | planned |

## Build

Requirements: git, [Rust](https://rustup.rs/),
[`just`](https://github.com/casey/just), and for the tests
[`reg-rs`](https://github.com/sw-cli-tools/reg-rs) and
[`sw-markdown-checker`](https://github.com/sw-vibe-coding/sw-markdown-checker)
(both built with `cargo install --locked --path .` from their
repositories); on Arch Linux also the `time` package (GNU time, for
`scripts/measure.sh`). Everything else is fetched at a pinned commit:
X_eTaL-ML at the commit in `XETAL_ML_COMMIT`, the X_eTaL and
X_eTaL-libraries commits it pins, and X_eTaL-extensions at the commit
in `EXTENSIONS_COMMIT`, into `work/` (from the sibling checkouts next
to this one when there are any, else from GitHub). It runs on
Linux only (Arch Linux is the machine it is tested on).

```bash
just                      # list the recipes
just xetal                # fetch the pinned repositories and build xetal and xetal-x (bin/)
just eval "'+ r_/ 1 2 3"  # 6: an expression, every library on the search path
just eval-x "'\"la:\" u_se< \"Linalg\"
la:s_vdS 2 2 r_eshape 3.0 0.0 0.0 4.0'"  # 4.0 3.0: with the linalg extension
just par jobs.txt         # run a job list on every core
just zoo fixture          # train a small zoo, one process a core (zoo/README.md)
just gate                 # every check
```

## Links

- Blog: [Software Wrighter Lab](https://software-wrighter-lab.github.io/)
- Discord: [Join the community](https://discord.com/invite/Ctzk5uHggZ)
- YouTube: [Software Wrighter](https://www.youtube.com/@SoftwareWrighter)

## Copyright

Copyright (c) 2026 Michael A Wright

## License

MIT. See [`LICENSE`](LICENSE) and [`COPYRIGHT`](COPYRIGHT).
