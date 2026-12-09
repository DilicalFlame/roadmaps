# The Build Systems Workspace

How to organize your work on the Build Systems roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/build-systems/workspace ~/src/build-hunter
```

```bash
cd ~/src/build-hunter && git init && ./q new e first-rule
```

On Windows, or in any PowerShell 7 session, run `./q.ps1` wherever this guide says `./q`: the same commands on the same files. Point it at the briefs with `$env:ROADMAPS = "$HOME/src/roadmaps"`.

## Why one workspace

Almost every quest here is a small project of several files: sources, a Makefile, a CMakeLists.txt, a script. Keeping them in one repository lets later quests reuse what earlier ones built, and lets you compare tools on the same code. Your toolkit grows with you instead of being rewritten for every quest.

## Layout

```
build-hunter/
├── quests/<rank>/<id>/   one folder per quest, from templates/quest
├── specimen/             a small C library, program and test with no build files
├── kit/                  your build toolkit, grown quest by quest
│   ├── mk/               reusable Make fragments
│   ├── cmake/            CMake modules (already on CMAKE_MODULE_PATH in the template)
│   ├── toolchains/       toolchain and cross files for CMake and Meson
│   └── scripts/          helpers: graph readers, auditors, timers
├── engine/               your own build tool, from B-Rank on
├── projects/<id>/        dungeons, raids, campaigns and bosses
├── templates/quest/      Makefile, CMakeLists.txt, CMakePresets.json, src/main.c, NOTES.md
├── q                     helper script
└── q.ps1                 the same helper for PowerShell
```

## The quest cycle

1. `./q new <rank> <id>` creates `quests/<rank>/<id>/` from the template. If `ROADMAPS` points to your clone of this repository, the brief is appended to `NOTES.md`.
2. Replace the template with what the quest asks for. The starting Makefile and CMakeLists.txt are already correct: out of tree builds, header dependencies, warnings, `.DELETE_ON_ERROR`.
3. `./q check <rank> <id>` builds with Make and with CMake and Ninja, then fails if a second build would still do work. A build that is not incremental is not finished.
4. Write in `NOTES.md` what you built and how you proved it, then commit the quest folder.

## Grow the kit

When a quest teaches something you will want again, such as a warnings module, a sanitizer preset, a jobserver aware script or a toolchain file, move it into `kit/` and use it from there. By C-Rank most quests should start by including something from the kit. Many A and S quests are really about turning the kit into tools other people can use.

## The specimen

Many quests say "your project" or "your library". When you have none at hand, use `specimen/`: it is small, has a test, and deliberately ships without build files. Building the same code with Make, CMake, Meson, Bazel and finally your own engine is the clearest way to see what each tool really does.

## Versions

Use current tools: GNU Make 4.4, CMake 4.x, Ninja 1.13, Meson 1.x, Bazel 9. If your distribution ships an older CMake, `pipx install cmake` gives the latest release. On macOS run GNU Make as `gmake` from Homebrew, because the system `make` is 3.81.
