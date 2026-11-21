# Engines

Programs written outside Lean, one folder each, in any language you know well:

- `satkit/`: DPLL, CDCL, DRAT output, DPLL(T) and the SMT solver.
- `holkernel/`: the LCF style kernel and its HOL library.
- `checker/`: the independent checker for Lean's export format.
- `assistant/`: your own proof assistant (S-Rank).
- `proverlab/`: data extraction, premise selection, search and evaluation.

Each engine has its own build, a test suite with known answers, and a README that says how to run it.
