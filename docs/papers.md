# Papers

The specification: every paper this repository builds on, read at
source (arXiv or the publisher), not from `docs/research.txt` (the
archival conversation, whose claims are checked below). Every equation
we implement cites its paper and equation or algorithm number; every
choice a paper leaves open is recorded here as ours, numbered P1, P2,
... The result classes are those of `docs/plan.md` (L11): exact,
numerical, conceptual, extension, negative.

Read at source 2026-12-16 and 2026-12-17, through arXiv's abstract and
full-text pages and, for Theta, its blog, its arXiv paper and its
repositories. All arXiv ids below verified against the arXiv API.

## The research conversation's claims, checked

| Claim (docs/research.txt) | Verdict |
| ------------------------- | ------- |
| Theta: ResNet-50 ImageNet top-1 original 76.3, decoded 60.4, after 10 latent refinement steps 67.4 | confirmed (blog and paper) |
| Theta: 2.8x fewer steps to a CIFAR-10 accuracy target than Adam | confirmed: 66% test accuracy, median 2,822 against 7,934 steps over 10 seeds (NiNo's published model: 3,542, 2.2x) |
| Theta sizes 200M / 1B / 3B | confirmed; each trained on 170B weight tokens (80k steps) |
| Theta: 256-value tokens | confirmed: 256 weights a token, sliced row by row, neuron by neuron |
| Theta: 2:1 latent | confirmed: 256-weight token in, 128-number latent out (a 2x compression) |
| Theta: 3B model, Dec 8 2026 release, 50,000 models from 3.2M+ | confirmed |
| Theta: "no separate arXiv preprint or PDF paper yet" | corrected: arXiv 2612.25075, submitted 2026-12-15 |
| Theta's direct predecessor is arXiv 2510.02096 ("HuggingSANE") | confirmed; the paper's own title is "Learning Model Representations Using Publicly Available Model Hubs"; "HuggingSANE" is a nickname (the overview figure's filename), the configurations are HF-Small and HF-Large |
| NiNo is arXiv 2409.04434, code at SamsungSAILMontreal/nino | confirmed; code and checkpoints MIT |
| The WSL survey is arXiv 2603.10090, Awesome-Weight-Space-Learning, co-authored by Borth | confirmed: "A Survey of Weight Space Learning: Understanding, Representation, and Generation"; Borth is a co-author; the survey does not cite TIES-Merging or task arithmetic |
| Theta code and checkpoints' licenses | checked: code MIT, the theta-200M checkpoint MIT; the paper CC BY-NC-SA 4.0 (nothing of it may be copied here) |

## Unterthiner et al., Predicting Neural Network Accuracy from Weights

Thomas Unterthiner, Daniel Keysers, Sylvain Gelly, Olivier Bousquet,
Ilya Tolstikhin. arXiv 2002.11448 (2020, v4 2021). Google Research.

What it claims. A trained network's accuracy can be predicted from
its weights alone, without input data. On the Small CNN Zoo -- four
collections of about 30k networks each (MNIST, Fashion MNIST,
grayscale CIFAR-10, grayscale SVHN), a fixed 4,970-weight CNN (three
16-filter conv layers, global average pooling, one dense layer),
one random hyperparameter configuration a network, 86 epochs -- a
gradient boosting machine on per-layer weight statistics reaches
R2 above 0.98 (CIFAR10-GS 0.984). Statistics beat the flattened
weights, the last layer alone, layer norms, and hyperparameters
(R2 0.934); the learning rate alone is near zero (R2 0.015).
Predictors transfer across datasets (Kendall tau 0.60 to 0.92) and
rank unseen ResNet-32 models.

What we take. The per-layer statistics W_L-tilde (Sec. 4.2): for each
layer, kernels and biases separately, the mean, the variance, and the
percentiles q in {0, 25, 50, 75, 100} -- 7 numbers a tensor; also the
L1 and L2 norms a layer. The R2 score against the best constant
prediction as the metric, and the hyperparameter-only predictor as a
baseline. The zoo design: one seed a configuration, so near-duplicate
networks cannot leak between splits. The observation that the bias
range (max minus min) of the first and last layers separates good
from bad networks -- our first scatter plot.

Gaps and our choices. Their estimator is a GBM; ours is ridge
regression, closed form through `la:l_stsq`, because the algorithms
here are X_eTaL (P1: features as above; P2: ridge, accepting their
L-Linear's 0.727 on the same features as the floor). Their networks
are convolutions on image datasets; ours are MLPs on generated tasks
(L6), so the numbers are not comparable -- class conceptual, never
presented as theirs. P3: one seed a zoo member (already L8/L9);
P4: R2 on test-zoo against the constant and hyperparameter baselines.

Used by. Saga 1 step 6 (experiment 01). Class reachable: conceptual.

## Frankle et al., Linear Mode Connectivity and the Lottery Ticket Hypothesis

Jonathan Frankle, Gintare Karolina Dziugaite, Daniel M. Roy, Michael
Carbin. arXiv 1912.05671 (ICML 2020).

What it claims. Networks trained from the same initialization with
different SGD noise (data order, augmentation) become linearly mode
connected early in training: ResNet-20 at iteration 2000 (3% of
training), VGG-16 at 1000 (1.5%), ResNet-50 at epoch 18. Stability
to SGD noise is measured by the interpolation barrier on the line
between two solutions (Sec. 2: the maximum error on the line minus the
mean of the endpoints' errors, 30 evenly spaced points, 3x3
initializations and data orders), with instability below 2% counting
as stable. Lottery-ticket subnetworks match full accuracy only when
stable, which happens once the "reset" is rewound into training
(Algorithm 2).

What we take. The interpolation barrier as the LMC metric; the 2%
threshold as "connected"; the finding that connectivity emerges with
training length, which Saga 2 measures against it. Their interpolation
uses 30 evenly spaced points; we use 21 (P5: 0 to 1 by 0.05, with the
endpoints), a grid fine enough for a barrier that is a smooth hump.

Gaps and our choices. They study one architecture on fixed datasets
with shared initialization; Saga 2's question (Entezari's) is about
independent runs. The barrier on loss (Git Re-Basin's Definition 2.2)
is our standard form (P6), not the error barrier Frankle leads with.

Used by. Saga 2 steps 3 and 5. Class reachable: numerical (the
barrier's value), conceptual (when it appears).

## Entezari et al., The Role of Permutation Invariance in Linear Mode Connectivity

Rahim Entezari, Hanie Sedghi, Olga Saukh, Behnam Neyshabur.
arXiv 2110.06296 (ICLR 2022).

What it claims. Conjecture 1: most SGD solutions can be permuted so
that no loss barrier (their Eq. 1: sup over alpha of the interpolated
loss minus the alpha-weighted endpoint losses) exists on the line
between any two. Aggregated over more than 3,000 networks (MLPs of
width up to 2^10, shallow CNNs, VGG, ResNet; MNIST, SVHN, CIFAR-10,
CIFAR-100), extensive attempts -- permutations found by simulated
annealing over the barrier, with the cheaper "permute, average, score
the average" objective SA2 -- fall short of refuting it. Theorem 3.1:
at initialization, wide one-hidden-layer ReLU networks have no
barrier, with error O-tilde(h^(-1/(2d+4))). Width helps: wider means
lower barriers.

What we take. The conjecture as Saga 2's hypothesis; their Eq. (1)
compared against Git Re-Basin's Definition 2.2 (they agree when the
endpoint losses are equal, which ours roughly are; P6 takes
Definition 2.2). The width dependence. Theorem 3.1's corollary for
our setting: random-init pairs should show no barrier once width is
enough -- a cheap property test before training anything.

Gaps and our choices. Their permutation search is simulated annealing
on the barrier; ours is Git Re-Basin's constructive matching (P7),
which is what a library can offer. Their experiments are image models;
ours are MLPs.

Used by. Saga 2 steps 2, 3 and 5. Class reachable: conceptual (the
conjecture at our scale), negative (a persistent barrier would be a
small-model counterexample worth reporting).

## Ainsworth et al., Git Re-Basin: Merging Models modulo Permutation Symmetries

Samuel K. Ainsworth, Jonathan Hayase, Siddhartha Srinivasa.
arXiv 2209.04836 (2022, v6 2023).

What it claims. Three methods permute one model's units into
alignment with another so the two can be merged in weight space:
activation matching (Eq. 1: a linear assignment problem on the
Frobenius inner product of the two models' activation matrices),
weight matching (Eq. 2, the "sum of bilinear assignments problem",
NP-hard for more than two layers, Lemma 1; solved by the coordinate
descent of Algorithm 1, a LAP a layer with the neighbors' permutations
fixed), and straight-through estimator matching (Eq. 3, gradient
learning of the permutation; best but costly). With these, the first
zero-barrier linear mode connectivity between independently trained
ResNets on CIFAR-10; barriers fall with width; a counterexample shows
LMC is a property of the optimization, not the architecture. The
permutation that preserves the function (Sec. 2): W'_l = P W_l,
b'_l = P b_l, W'_(l+1) = W_(l+1) P^T. The loss barrier (Definition
2.2, after Frankle et al.): max over lambda of the interpolated loss
minus half the sum of the endpoints' losses.

What we take. Everything of Saga 2: the permutation equations, the
barrier (P6), activation matching Eq. (1) and weight matching
Algorithm 1. P8: activation matching runs on a probe set (our
validation split, L9; the paper uses the training data, one pass).
P9: the algorithms are presented without bias terms; we include the
bias in the assignment cost, as their implementation does (b'_l = P
b_l joins W'_l = P W_l on one side of the LAP cost). P10: STE
matching (Eq. 3) is not implemented -- it needs gradients through the
model's loss, which X_eTaL-ML's Optim could do but at a cost the
saga does not need; extension class if ever wanted. Weight matching
needs a linear assignment solver: ours is the Hungarian solver of
Saga 2 step 2 (the plan's offer to X_eTaL-libraries), checked against
brute force at small widths.

Gaps and our choices. Their models are convolutions with residual
connections; ours are MLPs, where the equations apply unchanged.
Their merged-model experiments (Sec. 5.4, disjoint datasets) belong
to Saga 3's family setup.

Used by. Saga 2 steps 1, 2, 3, 4; Saga 3 step 3 (aligned averaging).
Class reachable: numerical (matching against brute force), conceptual
(barriers at our scale).

## Wortsman et al., Model Soups

Mitchell Wortsman, Gabriel Ilharco, Samir Yitzhak Gadre, Rebecca
Roelofs, Raphael Gontijo-Lopes, Ari S. Morcos, Hongseok Namkoong,
Ali Farhadi, Yair Carmon, Simon Kornblith, Ludwig Schmidt.
arXiv 2203.05482 (ICML 2022).

What it claims. Averaging the weights of models fine-tuned from one
shared initialization ("model soups", Sec. 2: theta_S = mean of the
ingredients) often beats the best individual model, at no inference
cost. The greedy soup (Recipe 1): sort candidates by held-out
validation accuracy, then add each to the soup only if the average's
validation accuracy does not drop. Interpolation works because
fine-tuned models lie in one basin; the "interpolation advantage"
grows as the angle between the two models' task vectors nears 90
degrees (Sec. 3.2).

What we take. Uniform and greedy soups for Saga 3 step 3, on our
validation split (L9); the interpolation advantage and the angle
analysis for Saga 3's report. P11: greedy soup as in Recipe 1,
validation accuracy the criterion; ties keep the candidate (their
"no worse than").

Gaps and our choices. Their ingredients come from hyperparameter
sweeps of large fine-tunes; ours are small specialists (Saga 3's
family). The learned soup (their Appendix I) is not taken (P12:
gradient-learned mixture weights are Saga 3 step 4's coefficient
search instead, by forward passes).

Used by. Saga 3 steps 3 and 5. Class reachable: conceptual.

## Ilharco et al., Editing Models with Task Arithmetic

Gabriel Ilharco, Marco Tulio Ribeiro, Mitchell Wortsman, Suchin
Gururangan, Ludwig Schmidt, Hannaneh Hajishirzi, Ali Farhadi.
arXiv 2212.04089 (ICLR 2023).

What it claims. A task vector (Sec. 2) is tau_t = theta_ft^t minus
theta_pre, applied as theta + lambda * tau. Negating forgets a task
with little change on control tasks; adding task vectors builds
multi-task models (98.9% of the two specialized models' normalized
accuracy when adding pairs); analogies tau_C + (tau_B - tau_A)
improve an unseen fourth task. Lambda is chosen on held-out
validation data. Task vectors from different tasks are near
orthogonal, which is why addition interferes little. Larger
fine-tuning learning rates hurt arithmetic.

What we take. The task vector and its operations (Sec. 2) for Saga 3
step 2, retention measured on the other tasks as they measure control
tasks. P13: lambda by validation only (L9), reported once on
test-zoo. The near-orthogonality observation feeds Saga 4 (deltas
sharing few directions is exactly the shared-basis hypothesis).

Gaps and our choices. Their models are CLIP and T5 fine-tunes; ours
are small MLP specialists from one base (their setting, smaller).
Their cosine-similarity analysis we repeat as a zoo statistic.

Used by. Saga 3 steps 2 and 5; Saga 4 step 1 (the deltas as a
matrix). Class reachable: conceptual, extension (retention across
many tasks at small scale is not their question).

## Yadav et al., TIES-Merging: Resolving Interference When Merging Models

Prateek Yadav, Derek Tam, Leshem Choshen, Colin Raffel, Mohit Bansal.
arXiv 2306.01708 (NeurIPS 2023).

What it claims. Merging task vectors fails through two
interferences: redundant small-magnitude changes, and sign
disagreement. TIES (Algorithm 1): (1) Trim -- keep each task vector's
top k% by magnitude, reset the rest to zero (top 20% costs nothing,
Fig. 3); (2) Elect -- the merged sign gamma_m = sgn of the sum of the
trimmed vectors; (3) Disjoint merge -- average, per parameter, only
the values whose sign matches gamma_m (the disjoint mean, ignoring
zeros); then theta_m = theta_init + lambda * tau_m. Without a
validation set their fixed recipe is k = 20%, lambda = 1 (task
arithmetic's recommended lambda is 0.4). Baselines: averaging, task
arithmetic, Fisher merging, RegMean.

What we take. Algorithm 1 verbatim for Saga 3 step 3, with the sign
masks computed through Bits (b34: b_itAnd, b_itOr, comparisons on
Int arrays) -- the reason ask E3 matters. P14: k in {5, 20, 50,
100}%, lambda in {0.4, 1} plus validation-chosen, the paper's own
settings. Fisher merging and RegMean are not implemented (RegMean
belongs to X_eTaL-WSP, plan L7; Fisher needs gradients).

Gaps and our choices. Their models are T5 and ViT fine-tunes; ours
are MLPs. sgn returns +1, 0, -1: zeros stay zero through every step
(follow their code, not a simplified sign).

Used by. Saga 3 steps 3 and 5. Class reachable: conceptual,
extension (interference between many small specialists).

## Schuerholt, Mahoney and Borth, Towards Scalable and Versatile Weight Space Learning (SANE)

Konstantin Schuerholt, Michael W. Mahoney, Damian Borth.
arXiv 2406.09997 (ICML 2024).

What it claims. SANE, a transformer autoencoder over weight tokens:
each weight matrix is reshaped to (c_out, c_r) and sliced row-wise
(the outgoing channel -- a neuron's incoming weights together) into
tokens of size d_t (289 for their CNNs, 288 for ResNet-18), with
position [n, l, k] (sequence, layer, token-in-layer); the encoder
(Eqs. 3-4) maps windows of tokens to per-token latents z in R^d_z
(d_z = 128) and the decoder reconstructs the tokens, trained with a
masked reconstruction loss (Eq. 5) and an NTXent contrastive loss on
permuted views (Eq. 6), gamma-weighted. A model embedding is the
"center of gravity" z_bar, the mean of its token latents; layer-wise
statistics come from std over tokens (Eqs. 8-9). Generation samples
per-token latents by kernel density estimation over prompt models
(Eq. 7), decodes, keeps the best by a metric, bootstraps. Trained on
the Schuerholt et al. model zoos (LeNet-scale CNNs about 2.5k
parameters; ResNet-18 zoos about 12M, 140 models each, epochs 1-25
pretrain and 26-50 holdout, 70:15:15 splits); beats prior
hyper-representations on accuracy and hyperparameter prediction,
initializes and transfers to unseen architectures (ResNet-18 prompts
generate ResNet-34), zero-shot 68.1% CIFAR-10 from sampled ResNet-18
weights. SANE preprocesses each zoo with git-re-basin-style alignment
before tokenizing.

What we take. For Mini-Theta (Saga 6): the shape of the whole
method -- tokens of a neuron's incoming weights, a per-token latent
bottleneck, the mean latent as the model embedding, reconstruction
plus (optionally) a contrastive term. P15: our token size is 256
(Theta's), not SANE's 288/289. P16: no haloing, no NTXent in the
first build (their gamma goes to 0 in ablations without collapse);
reconstruction only, as Theta. The zoo discipline (70:15:15, epoch
checkpoints, pretrain/holdout epoch separation) matches L8/L9
already. P17: alignment before tokenization (SANE's preprocessing):
Saga 2's canonical form applied to the zoo before Saga 6 trains on
it, exactly their pipeline.

Gaps and our choices. Theirs trains on 12M-parameter ResNets and
LeNet-scale CNNs with 456M+ parameters of encoder; Mini-Theta is an
MLP zoo at a few hundred thousand parameters of encoder. Their KDE
generation and bootstrapping are not taken (P18: sampling from a
Gaussian prior, the cVAE way, is Theta's and ours).

Used by. Saga 6 steps 1, 2, 3. Class reachable: conceptual,
extension.

## Falk et al., Learning Model Representations Using Publicly Available Model Hubs

Damian Falk, Konstantin Schuerholt, Konstantinos Tzevelekakis, Leo
Meynent, Damian Borth. arXiv 2510.02096 (2025). (The "HuggingSANE"
of the research conversation: the nickname is the overview figure's
filename; the configurations are HF-Small and HF-Large.)

What it claims. A SANE-style backbone (456M and 900M parameters)
trained on 2,000 vision models collected from Hugging Face (from
22,055 candidates): Masked Loss Normalization (Eq. 1: per-batch
token standardization, replacing per-layer normalization, which
needs homogeneous zoos), dense tokenization (whole-layer flattening,
0.01% padding against 20%), sinusoidal positional encodings
(SANE's learned position embeddings are 57M of 865M parameters and
cannot cover hub-scale models). It outperforms lab-zoo SANE on
ResNet-18 zoos and generalizes to unseen modalities (a vision-only
backbone initializes a GPT-2 that converges faster than random
init): curated zoos are not indispensable.

What we take. Context, and two choices kept in reserve for Saga 6
and later: MLN (their Eq. 1) if Mini-Theta ever trains across zoos
of different scales, where per-layer standardization cannot be
carried across; sinusoidal positions rather than learned ones at
our small scale too (P19: learned position tables are most of a
small model's parameters, their argument applies a fortiori).

Gaps and our choices. Their setting (heterogeneous, undocumented
models) is the opposite of ours (a controlled zoo, L8); we take the
lesson, not the setting.

Used by. Saga 6 (design notes). Class reachable: conceptual.

## Knyazev et al., Accelerating Training with Neuron Interaction and Nowcasting Networks (NiNo)

Boris Knyazev, Abhinav Moudgil, Guillaume Lajoie, Eugene Belilovsky,
Simon Lacoste-Julien. arXiv 2409.04434 (ICLR 2025). Code
github.com/SamsungSAILMontreal/nino, MIT license; checkpoints MIT;
the paper CC BY 4.0.

What it claims. Adam runs most optimization steps; every k steps a
nowcaster predicts the near-future weights: theta_hat_(t+k) =
theta_t + f(theta_t, theta_(t-1), ...). NiNo's nowcaster is a graph
neural network over the "neural graph" (nodes are neurons, edges
carry the connecting weights, Eq. 2; message passing Eqs. 5-7 with
mean aggregation; direct multi-step forecasting Eq. 8; L1 loss
Eq. 9), with fixes for attention (Eq. 4: query and key stay separate
one-dimensional edge features). It cuts tuned Adam's steps by about
half on average (48.9% across nine tasks; the C10-16 CIFAR-10 CNN is
one), about 30% for a 111M Llama-style model, with under 0.5%
wall-clock overhead. It improves on the weight nowcaster networks of
Jang et al. 2023 (a per-parameter MLP with context c = 5).

What we take. The nowcasting paradigm and its evaluation -- steps to
a target metric against the base optimizer, the claim Saga 7 step 1
tests. P20: the learned predictor starts as linear extrapolation
over past checkpoints (their "Linefit" baseline family), then a
small MLP on the deltas, not a GNN -- a graph over neurons is more
machinery than a small MLP zoo justifies (extension class if
wanted). The C10-16 task definition (the 14,666-weight CNN, 66%
target within 10,000 steps) is the yardstick Theta used and is
available as a reference point for our own tasks.

Gaps and our choices. Their graphs and transformers are out of scope
here (plan L2: libraries first). Their code is MIT but nothing of it
is copied (L3 of the sibling rules; this repository writes its own).

Used by. Saga 7 step 1. Class reachable: conceptual, extension,
negative (if extrapolation does not help on MLPs, that is a result).

## Han et al., A Survey of Weight Space Learning

Xiaolong Han, Zehong Wang, Bo Zhao, Binchi Zhang, Jundong Li, Damian
Borth, Rose Yu, Haggai Maron, Yanfang Ye, Lu Yin, Ferrante Neri.
arXiv 2603.10090 (2026). Resource:
github.com/Zehong-Wang/Awesome-Weight-Space-Learning.

What it claims. The first unified taxonomy of WSL: Weight Space
Understanding (symmetries, quotient geometry), Weight Space
Representation (embeddings, probing, retrieval) and Weight Space
Generation (hypernetworks, diffusion, merging, training
acceleration), with a table of model zoos as datasets
(Unterthiner's 120k CNNs, Eilertsen's 16k, Schuerholt's 27 zoos,
Honegger's 1.7M sparsified, and more) and a call for shared
benchmarks, which the field lacks.

What we take. The map: where each of our sagas sits (Saga 2 is WSU,
Sagas 1 and 6 are WSR, Saga 6-7 are WSG), and the zoo census for
L8's design. Two findings worth recording: the survey does not cite
TIES-Merging or task arithmetic (merging's canon is fragmented even
in a March 2026 survey), and no shared benchmark exists -- our
recorded, regenerable zoo (L8) is a small answer to that.

Gaps and our choices. A survey governs nothing by itself; every
method we build still cites the paper it comes from above.

Used by. Context for all sagas. Class reachable: none directly.

## Theta: A Foundation Model of Neural Networks

Boris Knyazev, Urban Lutz, Damian Falk, David Jin, Aron Asefaw, Leo
Meynent, Moritz Graevinghoff, Tobias Ettling, Konstantinos
Tzevelekakis, Rico Staedeli, Damian Borth (Weight Space Labs and
University of St. Gallen). Blog weightspacelabs.ai/theta (December
8, 2026); arXiv 2612.25075 (December 15, 2026, 30 pages); code
github.com/weightspacelabs/theta (MIT); checkpoints theta-200M,
theta-1B, theta-3B and the theta-embeddings dataset on Hugging Face
(MIT).

What it claims. A family of transformer autoencoders (200M, 1B, 3B)
pretrained on 170B weight tokens from 50,000 open-weight models
curated from 3.2M+ on Hugging Face. Tokenization: every weight
matrix is sliced into tokens of 256 weights, row by row, neuron by
neuron, zero-padded; each token carries its [row, column] position
as projected sinusoids, and LAPE, a language-augmented positional
embedding (a text encoder embeds the tensor's name and shape, e.g.
"name: blocks.0.mlp.fc1.weight, shape: (1536, 384)"). Each
256-weight token compresses to a 128-number latent (2x); the model
is a conditional VAE: Eq. (1), reconstruction MSE on
batch-standardized weights plus beta times the KL to a Gaussian
prior, beta = 2e-4 / 3e-4 / 6e-4 for 200M / 1B / 3B, ramped over the
first 20k steps; the decoder is conditioned on a 512-d text
description through AdaLN (dropped 10% of training). Training: 80k
steps of 1,024 windows of 2,048 tokens; Muon (lr 2e-3) on weight
matrices and AdamW on the rest, weight decay 0.1, cosine decay,
2,000 warmup steps, one 8xH100 node (the 3B in fp8). Capabilities
shown: embedding (94% same-domain nearest neighbors over the 50k),
reconstruction (an ImageNet ResNet-50: 76.3% original, 60.4%
decoded, 67.4% after 10 refinement steps; networks with BatchNorm
get their statistics recomputed on 512 unlabeled images), and
latent optimization (the C10-16 CIFAR-10 CNN, 14,666 weights, 126
latent tokens: w = w0 + dec(z) - dec(z0), trained with Adam on the
latents through the frozen decoder, reaching 66% test accuracy in
2.8x fewer steps than Adam on the weights, 2,822 against 7,934
median over 10 seeds; the first 1,500 steps hold every token at the
prior's norm, the "shell constraint"). Refinement: Adam on the
latents of a known network, matching the original weights only,
learning rate 0.05, 10 steps by default.

What we take. For Mini-Theta (Saga 6): the tokenization (256,
row-wise -- P15), the 2:1 bottleneck, the VAE objective (P21: batch
standardization and beta per scale, from Eq. (1); no text
conditioning, no LAPE at our scale -- a fixed per-layer embedding
says what LAPE's layer part says, P22), windows. The model embedding
as the mean of token latents (with SANE, P23). For Saga 6 step 6
(latent optimization): the w = w0 + dec(z) - dec(z0) form, the
steps-not-time caveat (a latent step costs 4-6x an Adam step at
200M scale -- their honesty is the reason L10 counts wall time), and
the 2.8x claim as the thing to test at small scale. For Saga 8 (the
optional reference run): theta-200M on this CPU machine, if the user
confirms L1's Python exception; the code is MIT and pip-installable
(wsl-theta).

Gaps and our choices. Theta trains on 50k heterogeneous models with
170B tokens on GPUs; Mini-Theta trains on our zoo (thousands of
small MLPs, L8) on CPUs -- every number will differ, and the class
of every result is conceptual or extension, never Theta's. Their
evaluation zoos are released (Hugging Face eval-model-zoos) but are
torchvision/timm-scale networks, out of scope here.

Used by. Saga 6 steps 1, 2, 3, 6; Saga 8 (reference). Class
reachable: conceptual, extension (and negative, if the 2.8x does not
survive small scale -- a result either way).

## What the papers change in the plan

Nothing in Sagas 1 to 4 changes: every step the plan names is
confirmed by its paper as read. Three notes for later sagas, recorded
in `docs/plan.md` with the date: Saga 6 takes Theta's token size and
VAE shape (P15, P21); Saga 7's nowcaster starts with linear
extrapolation (P20); the survey's zoo census and benchmark gap
strengthen L8's recorded-zoo discipline.
