# Mlp

an MLP as a value: flatten and back, forward, loss, accuracy, training, exact save and load

```
"m:" u_se< "Mlp"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Mlp.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, where it comes from |
| [`demos/`](demos/) | programs that use it |
| [`tests/`](tests/) | reg-rs baselines: the test programs, the exports' types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo-lib Mlp     # run its demos
just run-lib Mlp      # run its test programs
just test-lib Mlp     # check every baseline
```
