# Data

Nothing in this folder except these notes is committed.

- `raw/` holds downloaded or generated data. It is read only: never edit a raw file, write a script that produces a processed one. Record every file in `raw/SOURCES.md`.
- `processed/` holds outputs of code and can be deleted and rebuilt at any time.
- `external/` holds large public datasets fetched by a script that lives in the analysis or project that needs them.
