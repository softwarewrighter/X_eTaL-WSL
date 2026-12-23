# Mlp

A ReLU MLP as a value: flatten and back, forward with every layer's
input, loss, accuracy, training, exact save and load.

```
"m:" u_se< "Mlp"
```

`m` is the recommended alias. Run programs through `scripts/xt` (or
the `just` recipes), which puts every library on `XETAL_PATH`.

## Conventions

A model is a vector of boxed layers, each in X_eTaL-ML's NN layout
(stated once, here): from i inputs to o outputs an (i + 1) by o
matrix, one column per output, the bias the last row, applied as
`x nn:d_ense wb` to a batch x of one example per row. ReLU follows
every layer but the last, which gives the logits; softmax is in the
loss. A model is a value: training and editing give a new one, the
old is kept. Flattened, a model is one Float vector, its layers'
rows in order -- the form Sagas 2 to 4 work on.

The layout, the text form and much of the forward machinery are
X_eTaL-WSP's Model as read at its HEAD, adapted (ask M1 in
`docs/asks.md`); the flattening, the counted multiply-adds, the
gradient and the training are this repository's. The gradient is
checked against central finite differences in `tests/basics.xtl`
(they agree to 1e-8).

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `seed m:i_nit sizes` | `Int -> Int -> Box Float` | a network of those widths (inputs first, classes last), He for each ReLU layer, Xavier for the last, biases 0 |
| `m:s_izes m` | `Box a -> Int` | the widths, inputs first, classes last |
| `m:p_arams m` | `Box a -> Int` | how many numbers, biases included |
| `k m:l_ayer m` | `Int -> Box a -> a` | layer k (from 1), its bias the last row |
| `(k, wb) m:w_ith m` | `(Int, a) -> Box a -> Box a` | the model with layer k replaced, m unchanged |
| `m m:f_latten` | `Box Float -> Float` | the model as one Float vector, layers' rows in order |
| `v m:u_nflatten sizes` | `a -> Int -> Box a` | the model of those widths from v (an error if v's length is wrong) |
| `m m:l_ogits x` | `Box Float -> Float -> Float` | the last layer's outputs, one row per example (before softmax) |
| `m m:t_race x` | `Box Float -> Float -> (Box Float, Float, Int)` | every layer's input (x first), the logits, and the multiply-adds run |
| `x m:t_race2 m` | `Float -> Box Float -> Int` | just the counted multiply-adds (a program reports its own cost, L10) |
| `y m:l_osses z` | `Int -> Float -> Float` | each example's cross-entropy at its label |
| `(x, y) m:l_oss m` | `(Float, Int) -> Box Float -> Float` | the batch's mean cross-entropy |
| `y m:c_orrect z` | `Num a => Int -> a -> Float` | 1.0 where the largest logit is the label, else 0.0 |
| `y m:a_ccuracy z` | `Num a => Int -> a -> Float` | the fraction correct |
| `m m:g_radient (x, y)` | `Box Float -> (Float, Int) -> Box Float` | the mean loss's gradient, as a model (bias rows included) |
| `(m, lr, epochs) m:t_rain (x, y)` | `(Box Float, Float, Int) -> (Float, Int) -> Box Float` | after epochs full-batch Adam steps at lr, a new model |
| `m m:t_ext` | `Box a -> Char` | the model as text, each Float written to read back exactly |
| `m:p_arse t` | `Char -> Box a` | the model of t_ext's form |
| `m m:s_ave! path` | `Box a -> Char -> Char` | the text written to the file, gives the path |
| `m:l_oad path` | `Char -> Box Float` | the model a file holds |

A training step costs about three forward passes (measured:
`rec/bench`, mlp-100: 144.2e6 multiply-adds, 42 s on the Arch
machine).

## Examples

```
      m:s_izes 1 m:i_nit 2 20 20 2
2 20 20 2
      m:p_arams 1 m:i_nit 2 20 20 2
522
      mm := 1 m:i_nit 2 3 2
      fv := m:f_latten mm
      mm m_atch (fv m:u_nflatten 2 3 2)
1
```

## Demos

- [`demos/example.xtl`](../demos/example.xtl): a member trained from
  a seed on a generated task, saved, loaded, every accuracy exactly
  as recorded.

## Where it comes from

The layer layout, `i_nit`, `s_izes`, `p_arams`, `l_ayer`, `w_ith`,
`t_race`'s fold, the loss and accuracy functions, and the text form
are X_eTaL-WSP's `libs/Model` as read at its HEAD (2026-12-16),
adapted (ask M1 in `docs/asks.md`: the pair belongs in X_eTaL-ML).
The flattening and unflattening, the counted multiply-adds, the
gradient, the training and the save path's use are this repository's.
