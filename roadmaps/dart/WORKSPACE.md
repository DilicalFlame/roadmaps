# The Dart Workspace

How to organize the code you write while walking the Dart roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/dart/workspace ~/src/dart-hunter
```

```bash
cd ~/src/dart-hunter && git init && dart pub get && ./q new e hello-dart
```

On Windows, or in any PowerShell 7 session, run `./q.ps1` wherever this guide says `./q`: the same commands on the same files. Point it at the briefs with `$env:ROADMAPS = "$HOME/src/roadmaps"`.

## Why one workspace

If every quest is its own `dart create`, you rewrite the same helpers again and again, and nothing you build at E-Rank is there to help you at C-Rank. The roadmap is designed so that concepts stack, so your code should stack too.

One package for drills and quests gives you one `pubspec.yaml`, one analysis configuration, one place to run every test, and a library that grows with you. The same root is a [pub workspace](https://dart.dev/tools/pub/workspaces): bigger projects and Flutter apps are member packages with their own dependencies, all resolved together by one `pub get`.

## Layout

```
dart-hunter/
├── pubspec.yaml            the hunter package and the workspace root
├── analysis_options.yaml   strict analysis shared by everything
├── playground/             the quest you are on right now (ignored by git)
├── quests/<rank>/<id>/     every cleared drill and quest, a main.dart each
├── lib/hunter.dart         your own library: grows as the roadmap goes on
├── test/                   tests for the library
├── projects/<id>/          dungeons, raids, bosses and Flutter apps: one package each
├── data/                   input files shared by quests
├── templates/              the blank playground (main.dart and main_test.dart)
├── q                       helper script for the playground cycle
└── q.ps1                   the same helper for PowerShell
```

## The playground cycle

1. `./q new <rank> <id>` puts a fresh `main.dart` in the playground with a header naming the quest. If `ROADMAPS` points to your clone of this repository, the quest brief is copied into the header too.
2. Work and run with `./q play args...`. Add more files to the playground freely: `*_test.dart` files, helpers, fixtures. Tests in the playground run with `./q test`.
3. When the quest is cleared, `./q save` archives the whole folder to `quests/<rank>/<id>/`, resets the playground and prints the commit command.
4. `./q run <rank>/<id>` runs any old quest at any time without touching your playground. `./q load <rank>/<id>` brings it back into the playground to extend it.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`.

## Rules that keep the workspace healthy

- **Rule of two.** The second time you write the same helper, move it into `lib/` (or `lib/src/` behind an export in `lib/hunter.dart`) with a doc comment and a test. Archived quests then shrink to their `main` and an import of `package:hunter/hunter.dart`.
- **hunter is a real library.** No `main`, no printing unless that is the function's job, exceptions only for real errors, no `dynamic` in its API. `./q test` must stay green: formatted, analyzer clean with `--fatal-infos`, and every test passing.
- **Dependencies are shared.** `dart pub add` in the root adds a package for every quest at once, so a saved quest keeps compiling. Projects declare their own dependencies in their own `pubspec.yaml`, and the workspace resolves them all to one compatible set.
- **Archived quests are regression tests.** Keep each quest's tests next to it. If a change in `lib/` breaks an old quest, fix the quest or keep a compatible function: `./q test` analyzes and tests them all.
- **Big things get a package.** Drills and quests live in the playground cycle. Dungeons, raids and bosses get `./q project <id>`, which creates `projects/<id>/` with `dart create`, marks it `resolution: workspace`, points its analysis options at the root, and adds it to the workspace. Many of them become libraries later (the JSON parser, the isolate pool, the storage engine): promote the reusable parts into `lib/` or publish them as their own package.
- **Flutter apps are projects too.** `./q project <id> --flutter` creates the app with `flutter create`. Once a Flutter app joins, `q` runs `flutter pub get` for the whole workspace, so keep the Flutter SDK on your PATH from then on.
- **Generated code stays reproducible.** A project that uses `build_runner` either commits its generated files (each regeneration in its own commit) or ignores them and regenerates in CI. Pick one rule per project and write it in its README.
- **SDK and engine work is the exception.** Changes to the Dart SDK, the Flutter framework or engine, and firmware for embedded targets need their own checkouts and builds. Keep them in separate folders outside the workspace.
- **One commit per cleared quest.** The message names the quest (`Clear quest dart/hash-map-from-scratch`). Your git log becomes your quest history.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status dart`.

## Streaming tips

- Keep `playground/main.dart` and a terminal side by side. The quest header at the top of the file tells viewers what is being built.
- A file watcher such as `watchexec -e dart ./q play` reruns the playground on every save. For Flutter projects, `flutter run` with hot reload is the show.
- `./q run` makes it cheap to show an older quest when a viewer asks about it.
- `python3 system.py status dart` makes a good end of stream screen.
