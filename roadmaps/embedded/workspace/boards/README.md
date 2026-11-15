# Boards

One folder per board you own, named after it (for example `nucleo-f411` or `pico2`). Each holds:

| File | What it is |
|------|------------|
| `board.mk` | `CPU_FLAGS`, `LDSCRIPT`, `BOARD_SRC` and `FLASH_CMD` for the workspace Makefile |
| `board.h` | every pin and peripheral choice of this board, nothing else |
| `link.ld` | the linker script (the vendor's at first, your own from C-Rank on) |
| `startup.c` | vector table and reset handler (likewise) |
| `openocd.cfg` or `probe.toml` | debug probe configuration |
| `README.md` | links to the board's documents, jumpers and wiring notes |

Vendor headers (CMSIS and device files) go in `boards/<name>/vendor/` at a pinned version, with a note on where they came from.
