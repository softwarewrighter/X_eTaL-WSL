# Zoo

the manifest: a member from its line, its content hash, its task

```
"z:" u_se< "Zoo"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Zoo.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, where it comes from |
| [`demos/`](demos/) | programs that use it |
| [`tests/`](tests/) | reg-rs baselines: the test programs, the exports' types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo-lib Zoo     # run its demos
just run-lib Zoo      # run its test programs
just test-lib Zoo     # check every baseline
```
