# 01 Accuracy from weights

How much of a network's test accuracy its weight statistics alone
reveal, without running it.

Class: **conceptual**

After Unterthiner et al., "Predicting Neural Network Accuracy from
Weights" (arXiv 2002.11448; docs/papers.md). Theirs: about 30,000
convolutional networks an image dataset, gradient boosting. Ours:
2,000 small MLPs on three generated tasks, ridge regression. The
question is theirs; the numbers are not comparable.

## Question

Given only the statistics of an unseen network's weights, how close
is the predicted test accuracy? Weights are informative if this beats
the best constant (R2 above 0), and worth reading if it also beats, or
adds to, knowing how the network was trained.

## Setup

- Networks: the large zoo ([`rec/zoo/large`](../../rec/zoo/README.md)):
  1,400 train-zoo, 300 validation-zoo, 300 test-zoo. No two share a
  task seed or an init seed.
- Features ([`Inspect`](../../libs/Inspect/docs/README.md)): for the
  weights and the bias of each of the three layers, the paper's seven
  statistics (Sec. 4.2: mean, variance, five quantiles), then the L1
  and L2 norms: 54 numbers a network. Ours: each statistic's square as
  well, 108 in all, since ridge is linear and their estimator is not.
- Predictor: ridge in closed form (`la:s_olve`), features standardized
  on train-zoo, lambda from six values by R2 on validation-zoo.
- Baselines: the mean; the training settings (width, learning rate);
  settings with task and noise; and with task by noise.
- Fitted on train-zoo, chosen on validation-zoo; test-zoo scored once.

`rec/features.tsv` holds the features (six decimals), made by
`rec/extract.sh` from weights that are not committed ("just zoo large"
makes them again). The program needs only the committed files.

## Run

```bash
just run-exp 01        # about 17 s
just test-exp 01       # check its baseline
```

## Results

On the 300 unseen networks (accuracy 0.828 on average, standard
deviation 0.137):

| Predictor | R2 | Mean absolute error | Kendall's tau |
| --------- | -- | ------------------- | ------------- |
| the mean | 0.000 | 0.115 | - |
| width and learning rate | 0.004 | 0.115 | 0.05 |
| and task and noise | 0.894 | 0.034 | 0.82 |
| and task by noise | 0.966 | 0.014 | 0.87 |
| **weights: the paper's seven statistics** | 0.507 | 0.079 | 0.54 |
| **weights: and the norms** | 0.638 | 0.067 | 0.62 |
| **weights: and the squares** | **0.698** | 0.060 | 0.67 |
| weights and configuration together | 0.976 | 0.014 | 0.88 |

Accuracy itself is measured on 1,024 examples; that sampling noise
alone caps R2 at 0.994.

- **Weights alone reveal about 70 percent of the variance** in
  accuracy, where the training settings reveal none.
- **Knowing the task and its noise is far better.** In this zoo the
  configuration nearly fixes the accuracy, so the weights are an
  indirect reading of it.
- **The weights add a little beyond the configuration**: 0.966 to
  0.976. That is one split, without an error bar; on validation-zoo
  the gain was smaller (0.982 to 0.983).
- Within one task the weights (the predictor with squares) still give
  R2 0.36 (xor), 0.62 (spiral) and 0.39 (moons), so they do more than
  tell the tasks apart.

What matters, on validation-zoo, each with its squares: the most
telling part is layer 2's bias (R2 0.45 alone; the others 0.15 to
0.29), the most telling statistics the two norms (0.42 each), the
least the median (0.09).

Cost, 48 networks one after another (`rec/cost.tsv`, by
`rec/cost.sh`), after reading the weights:

| | Seconds a network |
| - | ----------------- |
| the statistics | 0.002 |
| running it on its 1,024 test examples | 0.31 (524,000 multiply-adds) |
| making those examples | 0.15 |

Reading is over 100 times cheaper than running, and needs no data. It
is also far less exact, and first needs a zoo of trained networks: the
124 hours of CPU time behind this one would run the 300 test networks
thousands of times. It pays only where data is missing or very many
networks must be ranked.

## Limits

- The statistics do not see the order of the hidden units, nor how
  weights pair up across layers.
- Settings hardly matter here (two of them, over narrow ranges); in
  the paper they give R2 0.934.
- One zoo, one split, one architecture depth; transfer to other tasks
  is not tested.
