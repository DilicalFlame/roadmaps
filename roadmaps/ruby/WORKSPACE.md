# The Ruby Workspace

How to organize the code you write while walking the Ruby roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/ruby/workspace ~/src/ruby-hunter
```

```bash
cd ~/src/ruby-hunter && git init && bundle install && ./q new e install-ruby
```

On Windows use `./q.ps1` in PowerShell 7, or `ruby q`, wherever this guide says `./q`. Bundler arrives at D-Rank; until you run `bundle install`, `./q` works with the gems Ruby ships with, Minitest included.

## Why one workspace

If every quest is a loose script in a random folder, you rewrite the same helpers again and again, every project needs its own Gemfile, and nothing you build at E-Rank is there to help you at C-Rank. The roadmap is designed so that concepts stack, so your code should stack too.

One workspace gives you one bundle, one place to run every test, and a library that grows with you.

## Layout

```
ruby-hunter/
├── Gemfile               the shared bundle: minitest, rake, rubocop, debug
├── hunter.gemspec        your own library as a gem, loaded with -Ilib
├── .rubocop.yml          lint settings for everything outside projects/
├── playground.rb         the quest you are on right now (ignored by git)
├── quests/<rank>/<id>.rb every cleared drill and quest, one file each
├── lib/hunter.rb         your own library: grows as the roadmap goes on
├── test/                 Minitest tests for hunter
├── projects/<id>/        dungeons, raids and bosses: full gems with their own gemspec
├── data/                 input files shared by quests
├── templates/quest.rb    the blank playground
├── q                     helper for the playground cycle, written in Ruby
└── q.ps1                 shortcut for PowerShell: ruby q
```

## The playground cycle

1. `./q new <rank> <id>` puts a fresh `playground.rb` in place with a header naming the quest. If `ROADMAPS` points to your clone of this repository, the quest brief is copied into the header too.
2. Work and run with `./q play args...`. Keep `./q test` and your editor's Ruby LSP close.
3. When the quest is cleared, `./q save` archives the file to `quests/<rank>/<id>.rb`, resets the playground and prints the commit command.
4. `./q run <rank>/<id>` runs any old quest at any time without touching your playground. `./q load <rank>/<id>` brings it back into the playground to extend it.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`.

## Rules that keep the workspace healthy

- **Rule of two.** The second time you write the same helper, move it into `lib/hunter.rb` (or a file under `lib/hunter/`) with a comment and a test in `test/`. Archived quests then shrink to their logic and a `require "hunter"` line.
- **hunter is a real library.** No printing unless that is the method's job, no `gets` hidden inside, errors as exceptions with clear messages. `./q check` (RuboCop and every test) must stay green.
- **Every quest file is loadable.** Keep the work in methods and run it under `main if $PROGRAM_NAME == __FILE__`. Tests sit at the bottom inside `if defined?(Minitest::Test)`, so `./q test` can load each file with Minitest and run them, and old quests stay regression tests. Each quest file runs in its own process, so two quests may both define `main`.
- **Dependencies are shared.** `bundle add <gem>` adds a gem for every quest at once. Projects declare their own dependencies in their gemspec.
- **Big things get a gem.** Drills and quests live in the playground cycle. Dungeons, raids and bosses get `./q project <id>`, a small gem with `lib/`, `test/`, a gemspec, a Gemfile and a Rakefile. Many of them become libraries later (the template engine, the ORM, the fiber scheduler); promote the reusable parts into `hunter` or publish them.
- **Rails apps and native code are the exception.** Rails applications, services with databases and CRuby builds need their own repository and toolchain. Keep them outside and link them from `projects/README.md`.
- **One commit per cleared quest.** The message names the quest (`Clear quest ruby/hash-table`). Your git log becomes your quest history.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status ruby`.

## Streaming tips

- Keep `playground.rb` and a terminal side by side. The quest header at the top of the file tells viewers what is being built.
- A file watcher such as `ls playground.rb | entr -c ./q play` reruns the playground on every save.
- `./q run` makes it cheap to show an older quest when a viewer asks about it.
- `python3 system.py status ruby` makes a good end of stream screen.
