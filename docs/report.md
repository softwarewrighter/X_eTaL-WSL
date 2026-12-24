# Results

What each saga found, each result with its class (`docs/plan.md`,
L11) and where its record is.

## Saga 1: foundations

**A population of networks can be trained and remade exactly on a CPU
server.** Class: numerical. 2,000 MLPs of 114 to 1,218 weights, on
three generated tasks at four noise levels, trained in 2 h 39 min on
24 cores (124 hours of CPU time); trained again from their manifest,
all 2,000 weight hashes are the same. Record:
[`rec/zoo`](../rec/zoo/README.md).

**The cost is the matrix product.** Class: numerical. 280 to 350 ns a
multiply-add in interpreted X_eTaL; 48 processes do 19 times the work
of one. Record: [`rec/bench`](../rec/bench/README.md).

**Weights alone reveal about 70 percent of the variance in accuracy.**
Class: conceptual (after Unterthiner et al.). Ridge regression on
per-layer weight statistics predicts the test accuracy of 300 unseen
networks with R2 0.70 (the paper's own seven statistics: 0.51).
Training settings alone give 0.00; being told the task and its noise
gives 0.97, so in this zoo the weights mostly reflect what the network
was trained on. The statistics cost under a hundredth of running the
network, but making the zoo behind the predictor cost far more than
running every network in it. Record:
[experiment 01](../experiments/01-accuracy-from-weights/README.md).

### What this changes for Saga 2

- The large zoo cannot be used for interpolation: no two members share
  a task seed, so no two learned the same data. Saga 2 needs pairs that
  differ only in their init seed.
- The statistics ignore the order of hidden units but not ReLU's
  rescaling, which changes them and leaves the function alone. A
  canonical form should fix both.
- At noise 0.2 and above all widths reach about the same accuracy, so
  barriers are better measured on tasks at noise 0.0 and 0.1.
