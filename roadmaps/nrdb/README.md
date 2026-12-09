# Non-Relational Databases: Documents, Keys, Graphs and Beyond

From your first document to building distributed stores of your own, with one store per data model: MongoDB, Redis, Cassandra with DynamoDB, Elasticsearch, Neo4j, Prometheus, S3, RocksDB and etcd.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the thirteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your stack, queries and code while you play |
| [workspace/](workspace) | a ready to copy workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

Valkey works wherever a quest says Redis. DynamoDB joins at B-Rank through DynamoDB Local, so no cloud account is needed. The build your own quests take any systems language and assume Rust.

```bash
python3 ../../system.py assess nrdb
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
