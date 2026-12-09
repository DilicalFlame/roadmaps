# The Java Workspace

How to organize the code you write while walking the Java roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/java/workspace ~/src/java-hunter
```

```bash
cd ~/src/java-hunter && git init && gradle wrapper && ./q new e install-jdk
```

The first E-Rank quests are about `javac`, `java` and JShell on their own, before any build tool. Do those by hand in the playground folder, then let the workspace build everything from the Maven quests on.

On Windows, or in any PowerShell 7 session, run `./q.ps1` wherever this guide says `./q`: the same commands on the same files. Point it at the briefs with `$env:ROADMAPS = "$HOME/src/roadmaps"`.

## Why one workspace

If every quest is its own project, you rewrite the same helpers again and again, and nothing you build at E-Rank is there to help you at C-Rank. The roadmap is designed so that concepts stack, so your code should stack too.

One Gradle build for every drill and quest gives you one place to run every test and a library that grows with you. Bigger projects get their own subproject in the same build, with their own dependencies.

## Layout

```
java-hunter/
├── settings.gradle.kts         finds hunter, the playground, every quest and every project on disk
├── build.gradle.kts            shared conventions: Java release, JUnit, compiler warnings, layouts
├── playground/                 the quest you are on right now (ignored by git)
│   ├── src/Main.java
│   └── test/MainTest.java
├── quests/<rank>/<id>/         every cleared drill and quest, same flat layout
├── hunter/                     your own library: src/hunter/... and test/hunter/...
├── projects/<id>/              dungeons, raids and bosses: standard Maven layout, own build.gradle.kts
├── data/                       input files shared by quests
├── templates/                  the blank playground
├── q                           helper script for the playground cycle
└── q.ps1                       the same helper for PowerShell
```

## The playground cycle

1. `./q new <rank> <id>` puts a fresh `src/Main.java` in the playground with a header naming the quest. If `ROADMAPS` points to your clone of this repository, the quest brief is copied into the header too.
2. Work and run with `./q play args...`. It builds through Gradle and then starts the program directly, so standard input, arguments and exit codes behave like a real command line tool. Add more classes, tests in `test/` and resources in `resources/` freely.
3. When the quest is cleared, `./q save` archives the whole folder to `quests/<rank>/<id>/`, resets the playground and prints the commit command.
4. `./q run <rank>/<id>` runs any old quest at any time without touching your playground. `./q load <rank>/<id>` brings it back into the playground to extend it.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`.

## Rules that keep the workspace healthy

- **Rule of two.** The second time you write the same helper, move it into `hunter` (or a subpackage such as `hunter.text`) with javadoc and a test. Archived quests then shrink to their `Main` and an `import hunter.*`.
- **hunter is a real library.** No `main`, no printing unless that is the method's job, exceptions that say what went wrong, no `System.exit`. `./q test` must stay green, and the compiler warnings (`-Xlint:all`) clean.
- **Every quest is a subproject.** Each folder under `quests/` becomes a Gradle project automatically, so archived quests keep compiling and their tests keep running as `hunter` changes. If a change in `hunter` breaks an old quest, fix the quest or keep a compatible method.
- **Dependencies live where they are used.** Shared test libraries are declared once in the root `build.gradle.kts`. A quest that needs a library adds a `build.gradle.kts` next to its `src/` with a `dependencies` block; projects declare their own.
- **Big things get a project.** Drills and quests live in the playground cycle. Dungeons, raids and bosses get `./q project <id>`, which creates `projects/<id>` with the standard `src/main/java` layout and its own build file. Many of them become libraries later (the JSON parser, the thread pool, the storage engine); promote the reusable parts into `hunter` or publish them as their own artifact.
- **Some quests need their own repository.** Maven only quests, multi module Maven builds, Android apps, OpenJDK patches and the N-Rank upstream work need the build system or repository of their target. Keep those in separate repositories and link them from your log.
- **One commit per cleared quest.** The message names the quest (`Clear quest java/hash-table-chaining`). Your git log becomes your quest history.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status java`.

## Streaming tips

- Keep `playground/src/Main.java` and a terminal side by side. The quest header at the top of the file tells viewers what is being built.
- `gradle --continuous :playground:installDist` rebuilds on every save; JShell is great for showing a single expression live.
- `./q run` makes it cheap to show an older quest when a viewer asks about it.
- `python3 system.py status java` makes a good end of stream screen.
