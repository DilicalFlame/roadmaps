# The System

The rules every roadmap in this repository follows. The same text, typeset, opens every PDF codex.

## Ranks

| Rank | Title | Base XP |
|------|-------|---------|
| E | Awakened | 10 |
| D | Initiate | 20 |
| C | Hunter | 40 |
| B | Gate Breaker | 80 |
| A | Elite | 160 |
| S | Sovereign | 320 |
| N | National Level | 640 |

Each roadmap gives every rank its own theme (for C: Awakening, The Grind, Dungeon Delving, ...). XP doubles per rank, which makes the difficulty curve logarithmic.

## Quest kinds

| Kind | XP multiplier | Typical effort |
|------|---------------|----------------|
| Drill | x1 | under an hour |
| Quest | x2 | an evening |
| Dungeon | x4 | a few days |
| Raid | x8 | weeks |
| Boss | x10 | the rank exam |

`XP = base XP of the rank x multiplier of the kind`. Every rank has at least one boss.

## Levels and hunter rank

- **Level** goes from 1 to 100: `level = 1 + floor(99 * sqrt(xp / total_xp))`, reaching 100 only when the whole catalog is cleared. Early levels are cheap, late ones expensive.
- **Hunter rank** is the first rank whose boss you have not beaten. Everyone starts at E. Beat all bosses and your title becomes **Monarch**.

## Tracks and the assessment

Every quest belongs to one skill track (for C: Core Language, Pointers and Memory, Networking, ...). `python3 system.py assess <id>` measures each track on its own:

1. A yes or no precheck: have you ever worked in this area? No means the track starts from the beginning.
2. Otherwise the System climbs the gates E, D, C, B, A, asking two questions per gate (`--per-gate N` to change). The first miss ends the climb.
3. Every quest at or below the highest passed gate in that track is cleared for you, and its XP counts.

S and N quests are never cleared by assessment. Prefer "I don't know" over guessing.

Shortcuts: `--declare` asks you to name your rank per track instead of answering questions, and `--set 'all=D,core=C'` sets placement non interactively.

## The hunter log

The assessment writes `roadmaps/<id>/hunter/HUNTER_LOG.md` (ignored by git, use `--log` to put it elsewhere, for example in your workspace repository):

- every quest you still have to clear, in catalog order. Nothing is held back: the assessment is the only thing that shortens the list (`--count N` caps it if you ever want a shorter log),
- quests cleared by assessment, folded away and already checked.

Check boxes as you clear quests. `python3 system.py status <id>` reads the log and prints your status window. `python3 system.py quests <id>` regenerates the log (after catalog changes, for example) and keeps every checked box. Each line carries an invisible `<!-- q:<id> -->` marker, which is how checks survive regeneration and catalog edits.

## The arsenal: everything at once

```bash
python3 system.py arsenal
```

One command for the whole repository. It refreshes every `CATALOG.md`, compiles every codex and rank book in parallel, asks whether you want to face the assessment of each roadmap that has no hunter log yet (Enter skips), and gathers the result in `arsenal/` at the repository root, ignored by git:

```
arsenal/
├── INDEX.md              every roadmap: your rank, open quests, links to all books and logs
├── codex/<id>.pdf        complete codices
├── ranks/<id>/<rank>.pdf one book per rank
└── hunter/<id>.md, .pdf  your hunter logs
```

Books compile in the background while you answer questions, and a live board follows the rest. A book is only recompiled when something it is made from changed (its quests, the roadmap's chapters, the shared theme), so the second run takes seconds. The per roadmap `build/` and `hunter/` folders stay where they are and remain the source; you may check boxes in `arsenal/hunter/<id>.md` too, the newer copy wins and is synced back by `arsenal`, `status` and `quests`.

Running it again only asks about roadmaps that still have no log; existing logs are kept (and refreshed if the catalog changed), and a log you deleted is rebuilt from its saved profile without questions. To retake one assessment on purpose:

```bash
python3 system.py arsenal --regenerate c
```

Options: `--regenerate c,rust` (retake these, ask nothing else), `--only c,rust`, `--jobs N`, `--rebuild` (ignore the cache), `--no-pdf` (logs and index only), `--no-assess` (never ask; existing logs are refreshed).

## Rules of the hunter

1. A quest is cleared when it builds without warnings, works on the inputs its brief describes, has at least a small test, and is committed.
2. Read specifications, manuals and man pages freely. Do not read someone else's solution before an honest attempt.
3. Bonus objectives give no XP.
4. Rank only rises by beating the boss of your current rank.
5. If a quest is beneath you, clear it fast. If it is beyond you, step back and return later.
6. Retake the assessment whenever you like.

## Commands

| Command | Does |
|---------|------|
| `python3 system.py list` | list roadmaps |
| `python3 system.py assess <id>` | assessment, profile, hunter log |
| `python3 system.py quests <id>` | regenerate the hunter log, keeping checks |
| `python3 system.py arsenal` | every roadmap's books and logs, cached and parallel, gathered in `arsenal/` |
| `python3 system.py status <id>` | status window from your checked boxes |
| `python3 system.py show <id> <quest>` | one quest by id or number |
| `python3 system.py build <id>` | CATALOG.md and the PDFs of one roadmap, skipping up to date ones (`--rank B`, `--hunter-only`, `--no-pdf`, `--markdown-only`, `--rebuild`) |
| `python3 system.py stats <id>` | counts per rank, kind and track |
| `python3 system.py lint <id or all>` | validate a catalog |
