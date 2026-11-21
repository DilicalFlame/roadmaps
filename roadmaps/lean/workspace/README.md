# Hunter Workspace

Your workspace for the Proof Systems and Lean roadmap. See the roadmap's `WORKSPACE.md` for the full guide. Quick start:

```bash
curl -L https://raw.githubusercontent.com/leanprover-community/mathlib4/master/lean-toolchain -o lean-toolchain
```

```bash
lake update && lake exe cache get && lake build
```

Every file under `Hunter/` builds without `sorry`. Engines in other languages live in `engines/`, informal proofs in `notes/`, blueprints in `blueprint/`.
