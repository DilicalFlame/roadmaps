# specimen

A small C library (`tally`, counts words) with a command line program and a test. It has **no build files on purpose**: many quests ask you to build it with a different tool, so you compare Make, CMake, Meson, Bazel and your own engine on identical code.

| Path | Role |
|------|------|
| `include/tally.h` | public header |
| `src/tally.c` | the library; honors `-DTALLY_VERSION="x.y.z"` |
| `app/main.c` | `tally [-n N] [files...]`, `tally --version` |
| `tests/test_tally.c` | exits 0 on success |

Put each build of it in the quest folder that asks for it (for example `quests/E/port-to-cmake/`) and point it at `../../../specimen`, or copy the specimen in when a quest changes the code.
