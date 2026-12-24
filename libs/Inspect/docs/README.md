# Inspect

what a network's weights show: statistics of each layer, distances between networks, in weights and in function

```
"i:" u_se< "Inspect"
```

`i:` is the recommended alias. Run programs through `scripts/xt`
(or the `just` recipes), which puts every library on `XETAL_PATH`.

A network is an [`Mlp`](../../Mlp/docs/README.md) model. The
statistics do not see the order of the hidden units: two networks
that differ only in that order have the same features, and are apart
by `d_istance` but not by `d_isagree` or `o_utput`.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `i:s_tats v` | `Num a => a -> Float` | mean, variance (population), minimum, lower quartile, median, upper quartile, maximum |
| `i:n_orms v` | `Float -> Float` | the L1 and L2 norms |
| `i:f_eatures m` | `Box Float -> Float` | 18 numbers a layer: `s_tats` and `n_orms` of its weights, then of its bias |
| `i:n_ames n` | `Int -> Box Char` | the names of those numbers for n layers: `w1.mean` ... `b1.l2`, `w2.mean` ... |
| `a i:d_istance b` | `Box Float -> Box Float -> Float` | the L2 distance between two networks' weights |
| `a i:c_osine b` | `Box Float -> Box Float -> Float` | the cosine of the angle between them |
| `n i:g_rid r` | `Int -> Float -> Float` | a probe set for two inputs: the n by n grid over [-r, r] squared |
| `X i:d_isagree (a, b)` | `Float -> (Box Float, Box Float) -> Float` | the fraction of the probe set X the two networks classify differently |
| `X i:o_utput (a, b)` | `Float -> (Box Float, Box Float) -> Float` | the mean L2 distance between their class probabilities on X |

## Examples

```
      i:s_tats 4.0 1.0 3.0 2.0
2.5 1.25 1.0 1.75 2.5 3.25 4.0
      s_hape i:f_eatures 1 m:i_nit 2 4 4 2
54
```

## Demos

- [`demos/example.xtl`](../demos/example.xtl): two trained networks
  of the fixture zoo, far apart in weights and close in function.

## Where it comes from

The statistics are those of Unterthiner et al. (arXiv 2002.11448,
Sec. 4.2), with quantiles interpolated as X_eTaL-libraries'
`Statistics` does; the norms, the distances and the grid are this
repository's.
