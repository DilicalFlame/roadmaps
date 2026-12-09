# AGENTS.md

Context for AI agents working in this repository. It is written so that you can build a **complete new roadmap without opening any existing roadmap**. Everything you need is here. Keep it in sync with `docs/AUTHORING.md` when formats change.

## What this repo is

Project driven learning roadmaps, one folder per field under `roadmaps/<id>/`, presented as a pixel art leveling system inspired by the hunter ranks of Solo Leveling (ranks, gates, bosses, a "system" window; never its characters, names or quotes). Each roadmap is a TOML catalog of 800+ quests. `system.py` assesses a learner per skill track, auto clears what they already know, issues **every** quest still open for them as a Markdown tasklist (never capped), and renders PDF books with a shared LaTeX theme. `python3 system.py arsenal` builds all roadmaps at once and gathers the books and logs in `arsenal/`. The engine is generic: **a new roadmap needs no Python or LaTeX changes.**

## Save tokens: what not to read

- Do not read `roadmaps/*/quests/*.toml`, `roadmaps/*/CATALOG.md` or `roadmaps/*/assessment.toml` of other roadmaps. They are huge. The formats and examples below replace them.
- Never read `assets/fonts/`, `build/`, `hunter/`, `arsenal/`, PDFs or `.git`.
- Do not read `engine/*.py` or `assets/latex/*.sty` unless the task is to change them.
- If you truly need one reference quest, use `python3 system.py show c <number>` (a few lines), not the files.
- Use `lint` and `stats` to check your work instead of re-reading files you wrote.
- A full PDF build takes minutes. Build one rank (`--rank E`) once to check the look. Otherwise use `--markdown-only`.

## Map

| Path | Purpose |
|------|---------|
| `system.py` | CLI entry point (Python 3.11+, stdlib only) |
| `engine/` | model and lint, progression math, assessment, Markdown and LaTeX renderers, scaffold, `arsenal.py` (build everything) |
| `arsenal/` | generated, gitignored: every codex, rank book and hunter log of every roadmap, with `INDEX.md` |
| `assets/` | shared fonts, `latex/pixelquest.sty` theme, `latex/pqsprites.tex`, `latex/chapters/system.tex` |
| `docs/THE_SYSTEM.md` | the game rules for learners |
| `docs/AUTHORING.md` | the same authoring rules, for humans |
| `roadmaps/<id>/` | one field: `roadmap.toml`, `quests/<RANK>.toml`, `assessment.toml`, `latex/*.tex`, `CATALOG.md`, `README.md`, `build.sh`, `build.ps1` |

## Workflow: create a new roadmap

1. `python3 system.py new <id> --title "<Full Title>"` creates the folder with every file stubbed with `TODO`.
2. **Plan before writing.** In a scratch file outside the repo, draft: 8 to 14 tracks, the seven rank themes, and a track x rank matrix of quest counts that meets the targets below. Research the field end to end, from absolute zero to its research frontier. Most of the effort belongs here.
3. Fill `roadmap.toml` (colors, rank themes, tracks). Commit.
4. Write `quests/E.toml`, run `lint` and `stats`, commit. Repeat for D, C, B, A, S, N, **one commit per rank file**.
5. Run `stats` and check the "open quests left" line. Add quests to C, B and A until placement at C still leaves about 450 or more. Commit each expansion.
6. Write `assessment.toml` until `lint` reports no missing gates. Commit.
7. Fill `latex/briefing.tex` (tools, references, how to organize work in this field). For a programming field, also add a `WORKSPACE.md` and, if useful, a `workspace/` template. Every sh helper in a workspace (`q`, scripts, sh recipes in a justfile or a glue Makefile) gets a PowerShell 7 twin next to it (`q.ps1`, `make.ps1`, `[windows]` recipes) with the same commands and the same files. Commit.
8. Fill `README.md`, add the roadmap to the table in the root `README.md`, run `python3 system.py build <id> --markdown-only` to write `CATALOG.md`, then `python3 system.py build <id> --rank E` once to check the PDF. Commit.

Commands: `lint <id>`, `stats <id>`, `show <id> <n>`, `build <id> [--rank X | --markdown-only | --no-pdf | --rebuild]`, `assess <id> --set 'all=D'` (quick non interactive test), `arsenal [--only <id> --no-assess]` (every roadmap at once).

## Builds and hunter logs (do not regress)

- **Hunter logs are never capped.** The assessment is the only thing that removes quests from a log; every quest it does not clear is listed, and `status` counts them all. `--count` exists only as an explicit opt-in. Never reintroduce a default cap or a "sealed gates, refill later" flow, and never write rank themes, briefings or READMEs that promise "the next 500 quests".
- **Per roadmap output stays where it is:** `roadmaps/<id>/build/` (generated `.tex`, PDFs, `.stamp` cache files) and `roadmaps/<id>/hunter/` (`profile.json`, `HUNTER_LOG.md`). They are the source of truth.
- **Gathering is the arsenal's job.** `python3 system.py arsenal` compiles everything in parallel, skips any book whose fingerprint (its `.tex` plus the theme, sprites, chapters and fonts it reads) is unchanged, asks before a question deck only for roadmaps with no hunter log (or the ones named with `--regenerate <id>`), never re-asks for existing logs, and mirrors the results into the root `arsenal/` (gitignored). A new roadmap is picked up automatically: do not add per roadmap gather scripts, extra output folders or copies of PDFs and logs anywhere else.
- A new kind of generated document belongs in `latex.plan()`, so `build`, the cache and the arsenal all see it; give it a place in `arsenal.organize()`.

## Formats

`roadmap.toml`:

```toml
id = "rust"
title = "The Rust Programming Language"
subtitle = "From the weakest hunter to national level"
language = "Rust"
quest_count = 500        # design target for the 500 rule, never a cap on the hunter log

[colors]                 # PDF theme from the field's logo or mascot, 6 digit hex
paper = "FBF3EC"         # page: very light tint (lightness about 95%), never dark
accent = "B7410E"        # headings, frames, tags: a darker brand color, readable as text on paper

[rank.E]                 # all seven: E D C B A S N
theme = "Awakening"      # short evocative name for the gate
summary = "One or two sentences on what this rank covers."
unlocks = "What the learner can do after clearing it."

[[track]]
id = "core"              # lowercase, hyphens allowed
name = "Core Language"
stat = "STR"             # 3 letters, shown in status windows
summary = "What the track trains."
precheck = "Have you written Rust programs with structs and enums before?"   # yes or no
```

`quests/<RANK>.toml` (file order is the recommended path, boss last):

```toml
[[quest]]
id = "hash-table-chaining"      # unique across the roadmap, lowercase and hyphens, never renamed later
title = "Hash Table, Chaining"
track = "dsa"
kind = "quest"                  # drill | quest | dungeon | raid | boss
brief = "Build a string to int hash map with separate chaining, resizing at a load factor, deletion, and iteration. Use it for word frequencies on a whole book."
skills = ["hash maps", "load factor"]
stretch = "Optional bonus objective, no XP."    # optional
```

`assessment.toml`:

```toml
[[question]]
track = "core"
gate = "C"                      # E D C B A only
prompt = "With int i = INT_MAX, what is the result of i + 1?"
code = '''
optional snippet
'''
options = ["INT_MIN", "0", "Undefined behavior", "An implementation defined value"]
answer = 3                      # 1 based; the CLI shuffles and adds "I don't know"
explain = "Signed overflow is undefined behavior."
```

## Design targets

The reference roadmap (C) has 858 quests: E 118, D 133, C 183, B 172, A 136, S 86, N 30, across 12 tracks, with 108 questions.

| Rank | Count | Kind mix | Level of work |
|------|-------|----------|---------------|
| E | 100 to 130 | about 90% drills, a few quests, 1 boss | first contact, tools, vocabulary |
| D | 120 to 150 | 75% drills, 25% quests, 1 boss | fundamentals used correctly |
| C | 150 to 190 | half drills, half quests, a few dungeons, 1 boss | real structure and tooling |
| B | 140 to 180 | quests and dungeons, some drills, a few raids, 1 boss | internals, projects of days |
| A | 110 to 140 | dungeons and raids, 1 boss | professional depth |
| S | 70 to 90 | raids, multi part campaigns ("OS 1: Boot", "OS 2: ..."), 1 boss | builds what others build on |
| N | 25 to 35 | raids and dungeons, 1 boss | upstream work, research, standards, teaching, mentoring |

- **The 500 rule:** `stats` must show at least 500 open quests when placed at D in every track, and about 450 or more when placed at C. Learners are often generalists who skip E and D.
- The counts above are the default. A roadmap whose field is genuinely larger may exceed the track and quest ranges when its owner asks for it (`server` does, with about 20 tracks and well over 2000 quests); keep the kind mix and level of work per rank.
- Every track should have quests in most ranks it can sensibly reach. Not every track starts at E (networking may start at C).
- XP is automatic: rank base (10, 20, 40, 80, 160, 320, 640) times kind multiplier (1, 2, 4, 8, 10). Never set XP or levels by hand.
- **Assessment:** two questions for every (track, gate) pair where that track has quests at that rank, gates E to A only. `lint` lists the missing ones.

## Writing quests

- **A brief is a specification, not a tutorial.** Say what to build and how to know it works, in one to three sentences. Do not explain how.
- Each quest builds on earlier ones and names them when it does ("Put your B+ tree under ...", "Grow your calculator into ..."). Capstones reuse earlier work.
- Size honestly for someone at that rank: drill is under an hour, quest an evening, dungeon a few days, raid weeks.
- No near duplicates. Vary the domain: tools, games, data formats, servers, science.
- `skills` are 1 to 4 short tags. `stretch` is optional and rare.
- Boss: one project combining the whole rank, title starts with `BOSS: `, id ends the file, skills `["everything from X-Rank"]`.
- Security content stays inside the learner's own environment. Attacking, breaking and exploiting anything the learner built or runs locally (their own code, containers, VMs, lab networks, devices, deliberately vulnerable services) is fair game and encouraged, always followed by the fix and a regression test. Never target systems, networks, accounts or services the learner does not own, and no malware for distribution or evasion of other people's defenses.
- Avoid recreating specific copyrighted games: say "falling block puzzle game", not the trademark.

## Writing assessment questions

A gate question must be instant for someone who could clear every quest of that rank in that track, and not guessable by someone who could not. Prefer "what does this print" and concrete facts over vague definitions. Four options, one clearly right, plausible distractors, a one line `explain`. Double check every answer index.

## Style rules (enforced by lint where possible)

- **No en dashes or em dashes anywhere**: TOML, LaTeX, Markdown, commit messages. Use a hyphen, comma, colon or a new sentence. `lint` rejects them, and `TODO` placeholders.
- Go easy on color. Never add colors: the palette is the roadmap's accent (`[colors]`), elite purple (S and N), danger red (bosses), gold (XP). Panels, rules and sprite shades are mixed from `paper` and `accent` automatically, so a roadmap sets only those two. If the brand color is too light to read (a yellow), use its dark partner as accent and the brand color as the paper tint. Avoid red, purple and gold accents: they clash with bosses, elite ranks and XP. New sprites go in `assets/latex/pqsprites.tex` (palette letters documented there).
- Quest kind icons are shared by every roadmap and must each have a distinct silhouette: drill a dumbbell, quest a sword, dungeon a gate, raid a skull, boss a horned skull. Never override them per roadmap, and never give two kinds the same shape (a new kind gets a new silhouette).
- Fonts are shared: Inter for body text, Plex Mono for code (`backticks` in briefs render as code), pixel fonts for headings and labels. Do not add fonts per roadmap.
- Anything a second roadmap could reuse belongs in `assets/`.
- Keep docs separate and focused. Do not pad READMEs.

## Git

- Small incremental commits with clear messages: what was added and why. One commit per rank file or logical step.
- Commit sources and `CATALOG.md`. Never commit `build/`, `hunter/` or `arsenal/` (already ignored).
- No model names or IDs in commits or files.

## Changing the engine (rare)

Only when the task asks for it. Ranks, kinds and XP live in `engine/model.py`, the level curve and selection in `engine/progression.py`, the PDF layout and the cached build driver in `engine/latex.py` and `assets/latex/pixelquest.sty`, the all roadmaps build in `engine/arsenal.py`. After an engine change run `lint all`, an `assess --set` plus `status` round trip, `build c --rank E`, and `arsenal --no-assess` twice (the second run must compile nothing).

## Done means

- `python3 system.py lint <id>` prints `clean`.
- `stats` meets the design targets and the 500 rule.
- `CATALOG.md` is regenerated, `build <id> --rank E` compiles, the root README lists the roadmap.
- Everything is committed in small steps and pushed to the working branch.
