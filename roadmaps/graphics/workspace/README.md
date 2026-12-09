# Graphics Hunter Workspace

Your workspace for the Computer Graphics roadmap. See the roadmap's `WORKSPACE.md` for the full guide. Quick start:

```bash
git init
```

```bash
make test
```

Every image in `reports/` names the scene, the reference it was compared with and the measured difference. Every timing names the GPU, the driver and the resolution. GPU captures stay out of git.

Without make, `./make.ps1 test` does the same in PowerShell 7.
