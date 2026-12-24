# Inspect

what a network's weights show: statistics of each layer, distances between networks, in weights and in function

```
"i:" u_se< "Inspect"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Inspect.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, where it comes from |
| [`demos/`](demos/) | programs that use it |
| [`tests/`](tests/) | reg-rs baselines: the test programs, the exports' types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo-lib Inspect     # run its demos
just run-lib Inspect      # run its test programs
just test-lib Inspect     # check every baseline
```
