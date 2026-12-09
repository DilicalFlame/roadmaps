# The Embedded Workspace

How to organize the firmware, hardware and gateware you produce while walking the embedded roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/embedded/workspace ~/src/embedded-hunter
```

```bash
cd ~/src/embedded-hunter && git init && ./q new e register-blink
```

On Windows, or in any PowerShell 7 session, run `./q.ps1` wherever this guide says `./q`: the same commands on the same files. Point it at the briefs with `$env:ROADMAPS = "$HOME/src/roadmaps"`.

## Why one workspace

Embedded quests stack harder than most: the ring buffer from D-Rank feeds the UART driver, which feeds the shell, which becomes the bootloader's transport at B-Rank. If every quest lives in its own vendor IDE project, you rewrite the same drivers for every board and lose the captures that proved they worked. One repository keeps code, boards, schematics and evidence together.

## Layout

```
embedded-hunter/
├── playground.c       the quest you are on right now (ignored by git)
├── quests/<rank>/     every cleared drill and quest, one file each, each with its own main
├── boards/<board>/    board.mk, board.h, linker script, startup, probe config, vendor headers
├── lib/               hardware free modules: ring buffers, CRC, fixed point, parsers, state machines
├── drivers/           register level drivers, built only for the target
├── tests/             host unit tests for lib/ and for drivers through fakes
├── projects/<id>/     dungeons, raids and bosses: their own build, still using lib/ and drivers/
├── hardware/<id>/     KiCad projects, BOMs and bring up logs
├── fpga/<id>/         HDL sources, testbenches and constraints
├── captures/          logic analyzer, scope and current captures that quests refer to
├── tools/             host scripts: plotters, protocol tools, flashers
├── templates/         the blank playground
├── Makefile           cross builds for a BOARD, host builds and host tests
├── q                  helper script for the playground cycle
└── q.ps1              the same helper for PowerShell
```

## The playground cycle

1. `./q new <rank> <id>` puts a fresh `main` in `playground.c` with a header naming the quest. If `ROADMAPS` points to your clone of this repository, the quest brief is copied into the header too.
2. Work with `make flash BOARD=<name>` for the target, or `./q host` for logic that runs on the PC. Write `BOARD = <name>` into `.board` to stop typing it. `make OPT=1` builds with `-Os`.
3. When the quest is cleared, `./q save` archives the file to `quests/<rank>/<id>.c`, resets the playground and prints the commit command.
4. `./q flash <rank>/<id>` flashes any old quest without touching your playground. `./q load <rank>/<id>` brings it back to extend it.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`.

E-Rank quests that use a vendor SDK or framework can live in its own project under `projects/` until you reach register level work. Move to this Makefile as soon as the bare metal track does.

## Rules that keep the workspace healthy

- **Boards are data.** Every pin, clock and peripheral choice lives in `boards/<name>/board.h`. Drivers and quests use names. Porting to a new board means a new folder, nothing else.
- **lib is hardware free.** Anything in `lib/` must build and pass its tests on the PC (`make test`, and regularly `make SAN=1 test`). If a module needs a register, it belongs in `drivers/` behind an interface `lib/` can fake.
- **Rule of two.** The second time you write the same helper, move it into `lib/` or `drivers/` with a header and a test. Archived quests then shrink to just their `main`.
- **Evidence goes in `captures/`.** Timing, protocol and power quests are cleared by measurement. Save the capture (`.sr`, scope screenshot or CSV) and name it after the quest.
- **Big things get a folder.** Dungeons, raids and bosses get `projects/<id>/` with their own build. Boards you design get `hardware/<id>/`, gateware gets `fpga/<id>/`. Promote reusable parts into `lib/` and `drivers/`.
- **Pin your vendors.** Vendor headers, SDKs and tool versions are recorded with the exact version, so a build from two years ago still builds.
- **One commit per cleared quest.** The message names the quest (`Clear quest embedded/register-blink`). Tag every image you flash to a board you keep.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status embedded`.

## Safety on the bench

- Current limit the bench supply on every first power up, and keep mains powered projects out of this workspace unless you are qualified for them.
- LiPo cells get a protection circuit, a fire safe place to charge and never a short.
- Security quests stay on your own devices and your own lab network.

## Streaming tips

- Put the logic analyzer or scope view next to the editor: the measurement is the proof.
- Keep the board on camera with a cheap document camera. LEDs and displays are the best content you have.
- `python3 system.py status embedded` makes a good end of stream screen.
