# The Shell Workspace

How to organize your work on the Shell Scripting roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/shell/workspace ~/src/shell-hunter
```

```bash
cd ~/src/shell-hunter && git init && ./q new e hello-script
```

On Windows, copy the folder the same way and use `./q.ps1` from PowerShell 7 instead of `./q`.

## Why one workspace

Shell quests are small, but they pile up fast and later ones reuse earlier ones: the script skeleton from D-Rank, your logging library, your todo tool, your tokenizer that grows into a shell. Keeping all of them in one git repository lets you reuse instead of rewrite, and lets you see your scripts improve rank by rank.

## Layout

```
shell-hunter/
├── quests/<rank>/<id>/      one folder per quest, from templates/quest
├── lib/                     your libraries: logging, strings, args, JSON, a PowerShell module
├── bin/                     finished tools, put on your PATH
├── projects/<id>/           dungeons, raids, campaigns and bosses, including your own shell
├── templates/quest/         main.sh, main.bats, main.ps1, main.Tests.ps1, main.cmd, NOTES.md
├── .shellcheckrc            ShellCheck settings for the whole tree
├── .editorconfig            indentation and line endings, also read by shfmt
├── .gitattributes           LF for scripts, CRLF for batch files
├── PSScriptAnalyzerSettings.psd1
├── q                        helper in POSIX sh
└── q.ps1                    the same helper for Windows
```

## The quest cycle

1. `./q new <rank> <id> [sh|ps1|cmd]...` creates `quests/<rank>/<id>/` with the kinds you ask for (Bash by default). If `ROADMAPS` points to your clone of this repository, the brief is appended to `NOTES.md`.
2. Replace the skeleton with what the quest asks for. `main.sh` already has strict mode, `getopts`, `log` and `die` on stderr, a cleanup trap and `main "$@"`; `main.ps1` has `CmdletBinding`, strict mode and stop on errors.
3. `./q check <rank> <id>` runs ShellCheck, shfmt, Bats, PSScriptAnalyzer and Pester on the quest, skipping the tools you have not installed yet. From D-Rank on, a quest is finished only when the check passes.
4. For POSIX quests, `./q shells <rank> <id> [script]` runs the script under every POSIX shell it finds (dash, Bash, ksh, mksh, zsh in sh mode, yash, BusyBox ash) and shows which ones fail.
5. Write in `NOTES.md` what you built and how you proved it, then commit the quest folder.

## Grow lib and bin

When a quest teaches something you will want again, move it into `lib/` and source or import it from there: a logging library, the safe config loader, string helpers, your argument parser, a PowerShell module with your advanced functions. Finished tools that you use every day go into `bin/`. By C-Rank most quests should start from something in `lib/`, and several A and S quests are really about turning `lib/` into something other people can install.

## Two worlds

Many quests ask for the same thing in Bash, PowerShell and batch, or on Linux and Windows. Keep one machine of each kind within reach: WSL2 or a Linux VM on Windows, or PowerShell 7 plus a Windows VM on Linux and macOS. Let `.gitattributes` handle line endings, because a batch file with LF endings and a shell script with CRLF endings both fail in confusing ways.

## Versions

Use current tools: Bash 5.3, PowerShell 7.5 or newer, dash and BusyBox for portability checks, ShellCheck, shfmt, bats-core, Pester 5 and PSScriptAnalyzer. macOS ships Bash 3.2 from 2007: install a current Bash with Homebrew, and keep the old one around for the portability quests.
