# Zoo

The manifest: a member's whole record as one line, its content hash,
and the task of its spec.

```
"z:" u_se< "Zoo"
```

`z` is the recommended alias. Run programs through `scripts/xt` (or
the `just` recipes), which puts every library on `XETAL_PATH`.

## Conventions

A manifest is one line a member (docs/plan.md, L8), tab-separated,
fixed columns -- the spec that drives generation, then what training
produced:

| # | Column | Kind |
| - | ------ | ---- |
| 1 | id | Int |
| 2 | task family (xor, spiral, moons) | Char |
| 3 | task seed | Int |
| 4 | task noise | Float |
| 5 | widths (one field, space-separated) | Int |
| 6 | init seed | Int |
| 7 | data seed (the task's; training is full-batch, so there is no data order) | Int |
| 8 | optimizer | Char |
| 9 | learning rate | Float |
| 10 | epochs | Int |
| 11 | checkpoint interval | Int |
| 12 | zoo split (1 train-zoo, 2 validation-zoo, 3 test-zoo; plan L9) | Int |
| 13-15 | train / validation / test accuracy | Float |
| 16-18 | train / validation / test loss | Float |
| 19 | multiply-adds of the training (evaluations not counted) | Int |
| 20 | wall seconds | Float |
| 21 | content hash of the final weights | Int |

The large zoo's weights are never committed (plan L8): a member
regenerates bit for bit from its line, on the machine that made it;
the fixture zoo in `zoo/` is the committed proof. The content hash is
32-bit FNV-1a over the model's text: integer arithmetic only, so the
same model hashes the same on every machine. Whether another machine
trains the same weights is a separate question (its `exp` and `log`
may differ in the last bit).

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `z:h_ash m` | `Box Float -> Int` | 32-bit FNV-1a over the model's text: the same model the same hash, any bit different another |
| `z:l_ine fields` | tuple -> Char | the member's whole record as one manifest line |
| `z:p_arse t` | Char -> tuple | the fields of a manifest line (z:l_ine's inverse) |
| `z:t_ask (family, seed, noise)` | spec -> task | the Tasks library's task: xor, spiral (two turns) or moons, from (seed, noise) |

## Examples

```
      a := 3 m:i_nit 2 4 2
      ha := z:h_ash a
      ha = z:h_ash b
1
      t := z:l_ine (7, "xor", 1001, 0.15, ...)
7 xor 1001 0.15 2 20 20 2 ...
```

## Demos

- [`demos/example.xtl`](../demos/example.xtl): a member's record
  line, its content hash, and the task its spec names.

## Where it comes from

Written for this repository (Saga 1 step 5); the zoo discipline it
serves is docs/plan.md's L8, L9 and L10.
