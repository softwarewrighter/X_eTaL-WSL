# Tasks

Generated tasks a linear model does not solve, seeded, pure, the same
on every machine.

```
"ta:" u_se< "Tasks"
```

`ta` is the recommended alias. Run programs through `scripts/xt` (or
the `just` recipes), which puts every library on `XETAL_PATH`.

Every number comes from one random sequence read by position (MINSTD,
a Lehmer generator), so a draw does not depend on what was drawn
before it, and everything is integer arithmetic until the last
division: the same bits on macOS and Linux (plan L12, measured in
`rec/bench/`). A task is a function of an example window `(j0, n)`:
`j0 + 1` to `j0 + n` of its examples, the same examples whatever else
was drawn. A task value for `ta:s_plit` is a lambda of the window,
`t := { w -> (seed, ...) ta:x_or w }` (a partial application is a
lambda in X_eTaL). The generator and the clusters task are
X_eTaL-WSP's design, adapted (ask M1 in `docs/asks.md`); the shapes,
the three-way split and the families are this repository's.

The splits (plan L9: train, validation, test) are disjoint windows of
a task's example numbers: 2048, 512, 1024 examples, so nothing is
drawn twice and no split can leak into another. A linear baseline
(softmax regression, Learn's `l_ogistic`) reaches about 0.5 test
accuracy on `x_or` and `s_piral` (the demo records it): the tasks are
for the MLPs, which solve them.

## Conventions

Inputs are one example per row (a matrix), labels a vector of class
numbers, 1 to k. The 2-input tasks (`x_or`, `s_piral`, `m_oons`)
spend the example's positions as: one uniform for a shape parameter,
two gauss numbers for noise; `c_lusters` follows X_eTaL-WSP. Related
variants for Saga 3's families are the same generator at another seed
or noise: `(1, 0.15) ta:x_or` and `(2, 0.15) ta:x_or` are two members
of one family.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `ta:l_ehmer (s, j)` | `(Int, Int) -> Int` | the MINSTD sequence from state s at positions j, each computed directly |
| `seed ta:u_niform j` | `Int -> Int -> Float` | the seed's uniform numbers at positions j, in (0, 1) |
| `seed ta:g_auss j` | `Int -> Int -> Float` | the seed's j-th standard normal numbers, by Irwin-Hall (no transcendental) |
| `ta:s_izes @` | `() -> Int` | the split sizes: 2048 train, 512 validation, 1024 test |
| `ta:i_ndices i` | `Int -> Int` | the example numbers of split i (1 train, 2 validation, 3 test) |
| `task ta:s_plit i` | `task -> Int -> (Float, Int)` | split i of a task: the inputs (rows) and labels |
| `(seed, s) ta:x_or (j0, n)` | task | quadrant points, the label by the product's sign: 1 where positive, 2 else |
| `(seed, turns, s) ta:s_piral (j0, n)` | task | two spiral arms, turns half-turns each, radius t, plus noise |
| `(seed, s) ta:m_oons (j0, n)` | task | two interleaved half-circles (the lower at (0.5, -0.25)), plus noise |
| `(seed, d, k, c, s) ta:c_lusters (j0, n)` | task | X_eTaL-WSP's clusters: d inputs, k classes, c centers, noise s |

## Examples

```
      ta:l_ehmer (1, 0 1 2 10000)
1 48271 182605794 399268537
      t := { w -> (1, 0.2) ta:x_or w }
      (X, y) := t ta:s_plit 3
      s_hape X
1024 2
```

## Demos

- [`demos/example.xtl`](../demos/example.xtl): two tasks with the
  linear baseline that cannot solve them, and a related variant.

## Where it comes from

The generator, `c_lusters` and the split discipline are
X_eTaL-WSP's `libs/Tasks` as read at its HEAD (2026-12-16), adapted
for this repository's three-way split and task shapes; ask M1 in
`docs/asks.md` asks that the pair move to X_eTaL-ML.
