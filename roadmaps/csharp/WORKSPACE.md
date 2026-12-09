# The C# Workspace

How to organize the code you write while walking the C# roadmap. A ready to copy template lives in [`workspace/`](workspace). It needs the .NET 10 SDK or newer, because drills and quests are file based apps: one `.cs` file you run with `dotnet run quest.cs`, no project file.

```bash
cp -r roadmaps/csharp/workspace ~/src/csharp-hunter
```

```bash
cd ~/src/csharp-hunter && git init && ./q new e install-dotnet-sdk
```

On Windows, or in any PowerShell 7 session, run `./q.ps1` wherever this guide says `./q`: the same commands on the same files. Point it at the briefs with `$env:ROADMAPS = "$HOME/src/roadmaps"`.

## Why one workspace

If every quest is its own `dotnet new console`, you end up with hundreds of project folders, you rewrite the same helpers again and again, and nothing you build at E-Rank is there to help you at C-Rank. The roadmap is designed so that concepts stack, so your code should stack too.

One workspace gives you one place for every quest, one `Directory.Build.props` with shared settings, one solution to test, and a library that grows with you.

## Layout

```
csharp-hunter/
├── Directory.Build.props   shared settings: latest C#, nullable on, implicit usings, analyzers
├── hunter.slnx             the solution: Hunter, Hunter.Tests and any project you add
├── playground/quest.cs     the quest you are on right now (ignored by git)
├── quests/                 every cleared drill and quest, one file based app each: <rank>-<id>.cs
├── Hunter/                 your own class library: grows as the roadmap goes on
├── Hunter.Tests/           xUnit tests for Hunter
├── projects/<id>/          dungeons, raids and bosses: full projects or solutions
├── data/                   input files shared by quests
├── templates/quest.cs      the blank playground
├── q                       helper script for the playground cycle
└── q.ps1                   the same helper for PowerShell
```

## The playground cycle

1. `./q new <rank> <id>` puts a fresh `quest.cs` in the playground with a header naming the quest. If `ROADMAPS` points to your clone of this repository, the quest brief is copied into the header too.
2. Work and run with `./q play args...`, or `./q play --release args...` for an optimized build. Need a package? `./q add Spectre.Console@<version>` adds a `#:package` directive to the file.
3. When the quest is cleared, `./q save` archives the file to `quests/<rank>-<id>.cs`, resets the playground and prints the commit command.
4. `./q run <rank>/<id>` runs any old quest at any time without touching your playground. `./q load <rank>/<id>` brings it back into the playground to extend it.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`.

The template references the library with `#:project ../Hunter/Hunter.csproj`. Playground and archive sit at the same depth, so the path works in both places. When a quest outgrows one file, run `dotnet project convert playground/quest.cs` and move the result to `projects/`.

## Rules that keep the workspace healthy

- **Rule of two.** The second time you write the same helper, move it into `Hunter/` with an XML doc comment and a test in `Hunter.Tests/`. Archived quests then shrink to their logic and a `using Hunter;` line.
- **Hunter is a real library.** No `Console` calls unless that is the method's job, exceptions only for real errors, guard clauses on public methods, nullable warnings at zero. It builds with warnings as errors.
- **Packages live in the file.** Each quest names its own packages with `#:package` directives, so an archived quest keeps building years later. Projects use their own `.csproj` or central package management.
- **Archived quests are regression checks.** `./q test` runs the solution's tests and then builds every archived quest. If a change in `Hunter` breaks an old quest, fix the quest or keep a compatible method.
- **Big things get a project.** Drills and quests live in the playground cycle. Dungeons, raids and bosses get `dotnet new <template> -o projects/<id>`, with their own tests added to `hunter.slnx` (`dotnet sln hunter.slnx add projects/<id>/...`). Promote reusable parts (the JSON parser, the collections, the result type) into `Hunter` or into their own library.
- **Some things live elsewhere.** The operating system, mobile apps and work on other people's repositories (the N-Rank upstream quests) need their own toolchains or repositories. Keep them outside the workspace and link to them from `projects/README.md`.
- **One commit per cleared quest.** The message names the quest (`Clear quest csharp/hash-table-chaining`). Your git log becomes your quest history.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status csharp`.

## Streaming tips

- Keep `playground/quest.cs` and a terminal side by side. The quest header at the top of the file tells viewers what is being built.
- `dotnet watch run playground/quest.cs` reruns the playground on every save, if your SDK supports watching file based apps. Otherwise a small loop with `entr` does the same.
- `./q run` makes it cheap to show an older quest when a viewer asks about it.
- `python3 system.py status csharp` makes a good end of stream screen.
