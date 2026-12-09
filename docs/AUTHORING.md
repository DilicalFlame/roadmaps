# Authoring a Roadmap

How to add a new field. The C roadmap in `roadmaps/c` is the reference example. AI agents: read `AGENTS.md` instead, it is self contained.

Start with the scaffold, which stubs every file with `TODO` placeholders that `lint` reports until they are filled:

```bash
python3 system.py new <id> --title "The Full Title"
```

## Files

```
roadmaps/<id>/
├── roadmap.toml       title, quest_count, rank themes, tracks
├── quests/E.toml      one file per rank: E, D, C, B, A, S, N
├── assessment.toml    question bank
├── latex/*.tex        hand written chapters, included in file name order after the shared rules
├── README.md          short index of the folder
├── build.sh           calls system.py build <id>
├── build.ps1          the same for PowerShell
└── CATALOG.md         generated, committed so it can be browsed on GitHub
```

Anything a second roadmap could reuse (sprites, fonts, theme macros, shared chapters) belongs in `assets/`, not in the roadmap folder.

## roadmap.toml

```toml
id = "c"
title = "The C Programming Language"
subtitle = "From the weakest hunter to national level"
quest_count = 500         # design target for the 500 rule in stats, never a cap on hunter logs

[colors]
paper = "F1F4F9"         # page tint for the PDFs, very light
accent = "34489C"        # headings, frames and tags, dark enough to read on paper

[rank.E]
theme = "Awakening"
summary = "What this rank covers, one or two sentences."
unlocks = "What you can do after clearing it."

[[track]]
id = "core"              # lowercase, used in quests and questions
name = "Core Language"
stat = "STR"             # short label for status windows
summary = "What the track trains."
precheck = "Have you ...?"   # yes or no question that opens the track in the assessment
```

All seven `[rank.X]` sections are required.

`[colors]` themes the PDFs after the field, usually its logo: C is steel blue on a cool white, Rust is rust orange on cream, JavaScript is charcoal on a pale yellow. Both keys are 6 digit hex values and `lint` checks them. Everything else (panels, rules, sprite shades) is mixed from these two.

## Quests

```toml
[[quest]]
id = "hash-table-chaining"   # unique in the roadmap, lowercase and hyphens, never change it once published
title = "Hash Table, Chaining"
track = "dsa"
kind = "quest"               # drill, quest, dungeon, raid or boss
brief = "The specification: what to build and what it must do."
skills = ["hash maps", "load factor"]
stretch = "Optional bonus objective."
```

- **Order matters.** Quests appear in file order, and file order is the recommended path. Put the boss last in its rank.
- **IDs are forever.** Hunter logs track progress by id. Renaming an id silently unchecks that quest for everyone.
- **A brief is a spec, not a tutorial.** Say what to build and how to know it works. Do not explain how.
- **Break only what you own.** Security quests may attack and exploit anything in the learner's own lab (their code, containers, VMs, local networks, devices), always ending in a fix and a regression test. Never anything the learner does not own.
- **Size honestly.** A drill is under an hour for someone at that rank, a raid is weeks.
- **Cover every track at every rank where it makes sense**, and make sure a learner placed at D in every track still has at least `quest_count` open quests ahead (about 450 or more when placed at C). `python3 system.py stats <id>` prints how many open quests remain for each uniform placement.

## Assessment questions

```toml
[[question]]
track = "core"
gate = "C"                   # E, D, C, B or A
prompt = "What is the result of i + 1 when i is INT_MAX?"
code = '''
optional code shown under the prompt
'''
options = ["INT_MIN", "0", "Undefined behavior", "An implementation defined value"]
answer = 3                   # 1 based
explain = "Shown when the answer is missed."
```

A gate question should be instant for someone who could clear every quest of that rank in that track, and unanswerable by guessing for someone who could not. Write at least two per gate. Lint reports every gate without a question.

## Style rules

- **No en dashes or em dashes**, anywhere: catalog, chapters, docs, commit messages. Use a hyphen, comma, colon or a new sentence. `lint` rejects them, and the LaTeX renderer splits `--` so it never becomes a dash.
- **Go easy on color.** The palette is the roadmap accent from `[colors]`, elite purple (S and N), danger red (bosses) and gold (XP), plus neutrals. All colors are tokens in `assets/latex/pixelquest.sty`. Do not add new ones for decoration, and pick an accent that is not red, purple or gold.
- **Pixel art is shared.** New sprites go in `assets/latex/pqsprites.tex` using the palette letters documented at its top.
- **One silhouette per quest kind.** The kind icons are shared by every roadmap: drill a dumbbell, quest a sword, dungeon a gate, raid a skull, boss a horned skull. Do not override them per roadmap, and never give two kinds the same shape.

## Checklist

```bash
python3 system.py lint <id>
```

```bash
python3 system.py stats <id>
```

```bash
python3 system.py build <id>
```

Commit the TOML sources, `CATALOG.md` and the chapters. PDFs, profiles and hunter logs stay out of git.

Hunter logs are never capped: they list every quest the assessment did not clear. Do not add per roadmap scripts that collect PDFs or logs somewhere else either; `python3 system.py arsenal` already builds every roadmap (cached and in parallel) and gathers everything in the ignored `arsenal/` folder.
