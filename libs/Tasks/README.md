# Tasks

generated tasks a linear model does not solve, seeded, split by example windows

```
"ta:" u_se< "Tasks"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Tasks.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, where it comes from |
| [`demos/`](demos/) | programs that use it |
| [`tests/`](tests/) | reg-rs baselines: the test programs, the exports' types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo-lib Tasks     # run its demos
just run-lib Tasks      # run its test programs
just test-lib Tasks     # check every baseline
```
