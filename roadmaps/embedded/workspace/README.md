# Embedded Hunter Workspace

My workspace for the embedded roadmap. The full guide is `WORKSPACE.md` in the roadmaps repository.

```bash
./q new d systick-registers
```

```bash
make flash BOARD=nucleo-f411
```

```bash
make test
```

```bash
./q save
```

Run `./q` (or `./q.ps1` in PowerShell) for every command and see the top of the `Makefile` for build options.
