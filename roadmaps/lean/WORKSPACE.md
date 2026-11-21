# The Proof Hunter Workspace

How to organize the proofs, libraries, engines and notes you produce while walking this roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/lean/workspace ~/src/hunter && cd ~/src/hunter && git init
```

```bash
curl -L https://raw.githubusercontent.com/leanprover-community/mathlib4/master/lean-toolchain -o lean-toolchain
```

```bash
lake update && lake exe cache get && lake build
```

The first E-Rank quests use a plain `lake new hello` project without Mathlib, so you see Lean on its own first. Move into this workspace when you reach the Mathlib quest.

## Why one workspace

Formal developments feed each other: your D-Rank formula type is the target of your C-Rank syntax category and your B-Rank reflective tautology tactic, your STLC checker grows into System F and then into the dependent checker of your own proof assistant, and your IMP semantics carries Hoare logic, a compiler and an abstract interpreter. One Lake project means every later quest can `import` the earlier ones, and one `lake build` checks everything you have ever proved.

## The one rule

Nothing under `Hunter/` contains `sorry` or `admit` on the main branch. Work in progress lives on a branch. Add a CI job (a C-Rank quest) that builds the project and fails when a `sorry` appears.

## Layout

```
hunter/
├── lakefile.toml          the Lake project, depends on Mathlib
├── lean-toolchain         copied from Mathlib, never edited by hand
├── Hunter.lean            imports every file, so lake build checks everything
├── Hunter/
│   ├── E/  D/  C/  ...    one file per quest or small group of quests, by rank
│   ├── Logic/             formulas, semantics, proof systems, completeness, model theory
│   ├── Scratch/           mathematics from scratch: your naturals, groups, quotients, reals
│   ├── Lang/              lambda calculi, IMP, semantics, Hoare logic, compilers
│   └── Tactic/            macros, tactics, simprocs, linters, reflective procedures
├── engines/               programs in other languages, each with its own build and tests
│   └── satkit/  holkernel/  checker/  assistant/  proverlab/
├── notes/                 informal proofs in LaTeX, one file per topic
└── blueprint/             leanblueprint sources for your larger formalizations
```

Quests in other proof assistants (Rocq, Isabelle, Agda, Metamath) go in `engines/other/<system>/`, each with the command that checks it.

## The quest cycle

1. Write the informal statement and proof in `notes/` first when the quest is mathematical.
2. State the theorem in Lean with `sorry`, build, and reread the statement against the informal one.
3. Search Mathlib for every lemma that sounds standard before proving it yourself, unless the quest says from scratch.
4. Prove it, split long proofs into named lemmas in the long lived library they belong to, and keep the quest file thin.
5. Run `#print axioms` on the main result, build the whole project, and commit with the quest id in the message.

## Engines

Every engine has a test suite with known answers: satisfiable and unsatisfiable instances for solvers, accepted and rejected declarations for checkers, problems with known proofs for provers. When a quest asks for certificates, check them with a tool you did not write, then later with one you verified yourself.

## Updating Mathlib

Bump Mathlib on purpose, not by accident: copy the new `lean-toolchain`, run `lake update`, `lake exe cache get` and `lake build`, and fix breakages in one commit. Keep a short log of what broke and why; the B-Rank maintenance quest builds on it.
