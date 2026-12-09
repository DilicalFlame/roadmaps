# The DSA Workspace

How to organize the code you write while walking the DSA roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/dsa/workspace ~/src/dsa-hunter
```

```bash
cd ~/src/dsa-hunter && git init && ./new-ds darray
```

## Why one workspace

The roadmap builds every structure before the algorithms that use it, and later structures are built on earlier ones: the stack on your dynamic array, Dijkstra on your heap, the LRU cache on your list and map. If each quest were its own project you would rewrite them again and again. Here every structure is written once, tested forever, and included by everything above it.

## Layout

```
dsa-hunter/
├── ds/<name>/          one folder per structure
│   ├── <name>.h        PCA and invariants block, struct, CMDQ prototypes
│   ├── <name>.c        the implementation
│   ├── test_<name>.c   randomized test against a reference, invariants after every mutation
│   ├── bench_<name>.c  optional: benchmarks for accelerator reports
│   └── deps            optional: structures it is built on, one per line
├── ds/_template/       x.h, x.c, test_x.c: the starting point of every structure
├── adt/                ADT contracts (queue.h, map.h, pq.h) and their shared test suites
├── algo/               algorithm quests, each with a main, including the structures they use
├── common/check.h      test harness: seeded PRNG, allocation counter, fault injection, CHECK_INV
├── common/bench.h      benchmark helper: monotonic clock, median of repetitions, CSV rows
├── reports/            accelerator reports and benchmark write ups
├── Makefile            make test, make bench, make algo A=..., SAN=1, OPT=1
├── new-ds              creates ds/<name>/ from the template
└── new-ds.ps1          the same in PowerShell
```

## The header is the design

Every `<name>.h` follows the same four part shape, which is the model of this roadmap:

1. **A comment block** with the PCA classification of every variable (each justified by the deletion test), the invariants numbered I1, I2, ..., and the ownership rules.
2. **The struct**, split into `/* Payload */`, `/* Controller */` and `/* Accelerator */` sections. An empty section stays, with `/* none */`.
3. **CMDQ prototypes**, grouped under Create, Mutate, Destroy and Query. Every Query takes a `const` pointer.
4. **`<name>_check_invariants`**, a Query that returns `NULL` or the name of the first broken invariant, and recomputes every Accelerator from the Payload.

Write the header first. If you cannot classify a variable or state an invariant, you are not ready to write the `.c` file.

## The test is the proof

`test_<name>.c` from the template already does what every build quest asks:

- a seeded random sequence of operations on your structure and on a reference too simple to be wrong (a fixed array, a sorted array, a linear scan), compared after every step;
- `CHECK_INV(<name>, &s)` after every mutation;
- `assert_no_leaks()` at the end, so Destroy is proven by the allocation counter;
- an allocation failure test: `alloc_fail_after(k)` makes the kth allocation fail, and the mutator must leave the structure unchanged and valid.

Structures allocate through `xmalloc`, `xcalloc`, `xrealloc` and `xfree` from `common/check.h` so the counter sees everything. When a test fails it prints its seed: `SEED=<n> make test DS=<name>` replays it exactly.

## The cycle

1. `./new-ds <name>` (or `./new-ds.ps1 <name>` in PowerShell) creates the folder from the template, renamed.
2. Replace the example bag in `<name>.h` with your PCA block, invariants and struct. Then write the `.c` and adapt the reference in the test.
3. `make test DS=<name>` while you work, `make SAN=1 test` before you commit. Use `OPT=1` only for benchmarks.
4. For an accelerator quest, add `bench_<name>.c`, measure with and without the accelerator (a compile time switch is easiest), and fill in a copy of `reports/TEMPLATE.md`.
5. For an ADT quest, put the contract in `adt/`, make every schema implement it, and run the same suite against each.
6. Commit once per cleared quest: `Clear quest dsa/dynamic-array-build`.

## Rules that keep the workspace healthy

- **Never copy a structure.** If a stack needs a dynamic array, list `darray` in `ds/stack/deps`. A bug fixed once is fixed everywhere.
- **`make SAN=1 test` stays green.** Every structure's test runs on every change, so an edit to the dynamic array that breaks the stack is caught at once.
- **Upgrades keep the old tests.** When an accelerator quest adds a tail pointer or a cached hash, extend the existing test; never weaken it.
- **Big projects get a folder.** Dungeons, raids and bosses live in `projects/<id>/` with their own Makefile pointing at `../../ds` and `../../common`.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status dsa`.
